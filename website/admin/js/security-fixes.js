// Global HTML Escaper
window.escapeHtml = function (str) {
  if (str === null || str === undefined) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
};
var escapeHtml = window.escapeHtml;

/**
 * 🔐 Admin Panel Security Fixes
 * 
 * SECURITY:
 * - Prevents XSS attacks via innerHTML
 * - Sanitizes HTML content with DOMPurify
 * - Uses textContent for plain text (safe by default)
 * - Creates elements programmatically (safest)
 * 
 * USAGE RULES:
 * 1. For PLAIN TEXT: Always use textContent (safest)
 *    element.textContent = userData.name;
 * 
 * 2. For HTML CONTENT: Use DOMPurify + innerHTML
 *    element.innerHTML = DOMPurify.sanitize(htmlContent);
 * 
 * 3. For COMPLEX MARKUP: Build with template + safe elements
 *    const div = document.createElement('div');
 *    const span = document.createElement('span');
 *    span.textContent = userInput;  // safe
 *    div.appendChild(span);
 */

/**
 * Safe HTML rendering with sanitization
 * ⚠️  USE ONLY WHEN HTML IS NEEDED (formatted content, links, etc.)
 * 
 * @param {string} html - HTML content to render
 * @param {HTMLElement} container - Container element
 * @param {Object} options - DOMPurify options (override defaults if needed)
 */
window.Security = window.Security || {};
window.Security.renderSafeHTML = function(html, container, options = {}) {
  if (!container || !html) return;
  
  // Default DOMPurify config (strict by default)
  const defaultConfig = {
    ALLOWED_TAGS: ['b', 'i', 'em', 'strong', 'p', 'br', 'a', 'ul', 'ol', 'li', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6'],
    ALLOWED_ATTR: ['href', 'target', 'class'],
    KEEP_CONTENT: true,
  };

  // Merge with provided options
  const config = { ...defaultConfig, ...options };

  // Sanitize HTML (removes scripts, dangerous attributes, etc.)
  const clean = DOMPurify.sanitize(html, config);
  
  // Set innerHTML with sanitized content
  container.innerHTML = clean;
};

/**
 * Safe text rendering (SAFEST - no HTML parsing ever)
 * ✅ USE THIS FOR ALL USER-PROVIDED TEXT
 * 
 * @param {string} text - Plain text content
 * @param {HTMLElement} container - Container element
 */
window.Security.renderSafeText = function(text, container) {
  if (!container) return;
  
  // textContent automatically escapes HTML entities
  // No HTML parsing happens - completely safe
  container.textContent = text;
};

/**
 * Create element safely with text content
 * ✅ USE THIS FOR BUILDING HTML STRUCTURE WITH USER DATA
 * 
 * @param {string} tagName - HTML tag name (e.g., 'div', 'span')
 * @param {Object} attributes - HTML attributes { class: 'btn', id: 'btn-1' }
 * @param {string} textContent - Safe text content (not HTML)
 * @returns {HTMLElement} - Created element
 */
window.Security.createSafeElement = function(tagName, attributes = {}, textContent = '') {
  const el = document.createElement(tagName);
  
  // Set attributes safely
  Object.entries(attributes).forEach(([key, value]) => {
    if (key === 'class') {
      el.className = value;
    } else if (key.startsWith('data-')) {
      el.setAttribute(key, value);
    } else {
      el.setAttribute(key, value);
    }
  });
  
  // Set text content (safe - no HTML parsing)
  if (textContent) {
    el.textContent = textContent;
  }
  
  return el;
};

/**
 * Render a list of items safely
 * ✅ USE THIS FOR DISPLAYING USER LISTS
 * 
 * @param {Array} items - Array of items { name, email, etc. }
 * @param {HTMLElement} container - Container to append to
 * @param {Function} renderItem - Function to render each item
 */
window.Security.renderSafeList = function(items, container, renderItem) {
  if (!container) return;
  
  container.innerHTML = ''; // Clear container
  
  items.forEach(item => {
    const el = renderItem(item);
    if (el) container.appendChild(el);
  });
};

/**
 * Build info grid safely (for displaying booking details, user info, etc.)
 * ✅ USE THIS FOR DETAIL VIEWS
 * 
 * @param {Array} items - Array of { label, value, className }
 * @returns {HTMLElement} - Grid container
 */
window.Security.buildInfoGrid = function(items) {
  const grid = document.createElement('div');
  grid.className = 'info-grid';
  grid.style.display = 'grid';
  grid.style.gap = '20px';
  
  items.forEach(item => {
    const itemDiv = document.createElement('div');
    itemDiv.className = 'info-item';
    
    // Label
    const label = document.createElement('div');
    label.className = 'info-label';
    label.textContent = item.label;  // ✅ Safe
    
    // Value
    const value = document.createElement('div');
    value.className = 'info-value' + (item.className ? ' ' + item.className : '');
    
    // Handle different value types
    if (item.valueHTML) {
      // For pre-sanitized HTML (like badges, formatted content)
      value.innerHTML = window.DOMPurify.sanitize(item.valueHTML);
    } else {
      // For plain text
      value.textContent = item.value || '—';  // ✅ Safe - no HTML parsing
    }
    
    itemDiv.appendChild(label);
    itemDiv.appendChild(value);
    grid.appendChild(itemDiv);
  });
  
  return grid;
};

/**
 * Clear and append HTML safely
 * ✅ USE THIS TO REPLACE .innerHTML = ... patterns
 * 
 * @param {HTMLElement} container - Container to clear and fill
 * @param {string|HTMLElement} content - HTML string (will sanitize) or element
 */
window.Security.setContent = function(container, content) {
  if (!container) return;
  
  container.innerHTML = ''; // Clear
  
  if (typeof content === 'string') {
    // Sanitize HTML string before adding
    const safe = window.DOMPurify.sanitize(content);
    container.innerHTML = safe;
  } else if (content instanceof HTMLElement) {
    // Append element directly (already safe if built programmatically)
    container.appendChild(content);
  } else if (Array.isArray(content)) {
    // Append multiple elements
    content.forEach(el => {
      if (el instanceof HTMLElement) container.appendChild(el);
    });
  }
};

/**
 * Safe element creation (programmatic - safest)
 * 
 * @param {string} tagName - HTML tag name
 * @param {Object} attributes - Element attributes
 * @param {string} textContent - Text content
 * @returns {HTMLElement} Created element
 */
function createSafeElement(tagName, attributes = {}, textContent = '') {
  const element = document.createElement(tagName);
  
  // Set attributes
  Object.entries(attributes).forEach(([key, value]) => {
    element.setAttribute(key, value);
  });
  
  // Set text content (safe - no parsing)
  if (textContent) {
    element.textContent = textContent;
  }
  
  return element;
}

/**
 * Safe data table rendering
 * 
 * @param {Array} rows - Array of row data objects
 * @param {HTMLElement} tableBody - Table body element
 * @param {Array} columns - Column names to display
 */
function renderSafeTable(rows, tableBody, columns) {
  if (!tableBody || !rows) return;
  
  // Clear existing rows
  tableBody.innerHTML = '';
  
  // Create rows safely
  rows.forEach(row => {
    const tr = createSafeElement('tr');
    
    columns.forEach(col => {
      const td = createSafeElement('td');
      const value = row[col];
      
      // Render value safely based on type
      if (typeof value === 'object') {
        // For objects, show JSON (sanitized)
        td.textContent = JSON.stringify(value);
      } else if (value && value.toString().includes('<')) {
        // If value contains HTML, sanitize it
        renderSafeHTML(value.toString(), td);
      } else {
        // Safe plain text
        renderSafeText(value || '', td);
      }
      
      tr.appendChild(td);
    });
    
    tableBody.appendChild(tr);
  });
  
  console.log(`✅ Table rendered safely with ${rows.length} rows`);
}

/**
 * Safe user data rendering (common in admin panels)
 * 
 * @param {Object} userData - User data object
 * @param {HTMLElement} container - Container element
 */
function renderSafeUserCard(userData, container) {
  if (!container) return;
  
  container.innerHTML = '';
  
  // Create safe elements
  const name = createSafeElement('h3', {}, userData.name);
  const email = createSafeElement('p', {}, userData.email);
  const role = createSafeElement('span', {}, userData.role);
  
  container.appendChild(name);
  container.appendChild(email);
  container.appendChild(role);
  
  console.log('✅ User card rendered safely');
}

/**
 * Initialize admin panel security
 */
document.addEventListener('DOMContentLoaded', () => {
  // Load DOMPurify from CDN
  if (typeof DOMPurify === 'undefined') {
    console.error('❌ DOMPurify library not loaded. Add to HTML:');
    console.error('<script src="https://cdn.jsdelivr.net/npm/dompurify@3.0.6/dist/purify.min.js"></script>');
  } else {
    console.log('✅ DOMPurify loaded - HTML sanitization ready');
  }
});

// Expose to global scope for use in other scripts
window.Security.createSafeElement = createSafeElement;
window.Security.renderSafeTable = renderSafeTable;
window.Security.renderSafeUserCard = renderSafeUserCard;
