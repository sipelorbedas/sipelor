#!/bin/bash

# ============================================
# SSL Certificate Monthly Check — SIPELOR BEDAS
# ============================================
# Run this script monthly (1st of each month)
# to check Supabase SSL certificate expiry
# and compare the live SPKI pin against ssl_config.dart.
#
# Requirements: openssl, base64
# Last Updated: 2026-10-07

SUPABASE_DOMAIN="gbhprmibbcqfwjgrkfzq.supabase.co"
EXPIRY_WARNING_DAYS=30
CURRENT_PRIMARY_PIN="yyBDqvMo9Jc2CwnVJBDj8TE8u5xHielbUS/+h7VM2xs="

echo "================================"
echo "🔐 SSL Certificate Check"
echo "================================"
echo ""
echo "Domain: $SUPABASE_DOMAIN"
echo "Check date: $(date)"
echo ""

# Get certificate details
echo "Fetching certificate..."
CERT_INFO=$(openssl s_client -servername $SUPABASE_DOMAIN \
  -connect $SUPABASE_DOMAIN:443 2>/dev/null \
  | openssl x509 -noout -text)

# Extract expiry date
EXPIRY_DATE=$(echo "$CERT_INFO" | grep "Not After" | sed 's/.*Not After : //')
echo "Certificate expiry: $EXPIRY_DATE"

# Calculate days until expiry
EXPIRY_EPOCH=$(date -d "$EXPIRY_DATE" +%s 2>/dev/null || date -jf "%b %d %T %Y %Z" "$EXPIRY_DATE" +%s)
NOW_EPOCH=$(date +%s)
DAYS_UNTIL_EXPIRY=$(( ($EXPIRY_EPOCH - $NOW_EPOCH) / 86400 ))

echo "Days until expiry: $DAYS_UNTIL_EXPIRY days"
echo ""

# Extract SPKI SHA-256 pin from live certificate
echo "Extracting SPKI pin..."
LIVE_PIN=$(openssl s_client -servername $SUPABASE_DOMAIN \
  -connect $SUPABASE_DOMAIN:443 2>/dev/null \
  | openssl x509 -pubkey -noout \
  | openssl pkey -pubin -outform DER 2>/dev/null \
  | openssl dgst -sha256 -binary \
  | openssl enc -base64)

echo "Live SPKI Pin:    $LIVE_PIN"
echo "Config Pin:       $CURRENT_PRIMARY_PIN"
echo ""

# Pin comparison
if [ "$LIVE_PIN" == "$CURRENT_PRIMARY_PIN" ]; then
  echo "✅ PIN MATCH: Live certificate matches ssl_config.dart"
  PIN_STATUS=0
else
  echo "⚠️  PIN MISMATCH: Live certificate does NOT match ssl_config.dart!"
  echo "   ACTION: Update primaryCertificatePin in lib/config/ssl_config.dart"
  echo "   AND update network_security_config.xml"
  PIN_STATUS=1
fi
echo ""

# Warning levels
if [ $DAYS_UNTIL_EXPIRY -lt 0 ]; then
  echo "🔴 CRITICAL: Certificate has EXPIRED!"
  echo "Action: Update certificate pin immediately"
  EXIT_CODE=2
elif [ $DAYS_UNTIL_EXPIRY -lt 7 ]; then
  echo "🔴 URGENT: Certificate expires in $DAYS_UNTIL_EXPIRY days!"
  echo "Action: Update certificate pin THIS WEEK"
  EXIT_CODE=2
elif [ $DAYS_UNTIL_EXPIRY -lt 30 ]; then
  echo "🟠 HIGH: Certificate expires in $DAYS_UNTIL_EXPIRY days"
  echo "Action: Schedule certificate pin update"
  EXIT_CODE=1
else
  echo "🟢 OK: Certificate expires in $DAYS_UNTIL_EXPIRY days"
  EXIT_CODE=0
fi

echo ""
echo "================================"
echo "Files to update when pin changes:"
echo "  1. lib/config/ssl_config.dart"
echo "  2. android/app/src/main/res/xml/network_security_config.xml"
echo "  3. docs/SSL_CERTIFICATE_PIN_UPDATE_GUIDE.md"
echo "================================"

# Return highest severity
if [ $PIN_STATUS -gt $EXIT_CODE ]; then
  EXIT_CODE=$PIN_STATUS
fi

exit $EXIT_CODE
