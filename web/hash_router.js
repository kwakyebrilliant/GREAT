// Hash-based routing for Flutter web
(function() {
  'use strict';
  
  // Store the original pushState and replaceState methods
  const originalPushState = history.pushState;
  const originalReplaceState = history.replaceState;
  
  // Override pushState to handle hash changes
  history.pushState = function(state, title, url) {
    if (url && url.includes('#/dashboard')) {
      // Trigger a custom event for hash changes
      window.dispatchEvent(new CustomEvent('hashchange', {
        detail: { hash: url.split('#')[1] }
      }));
    }
    return originalPushState.apply(history, arguments);
  };
  
  // Override replaceState to handle hash changes
  history.replaceState = function(state, title, url) {
    if (url && url.includes('#/dashboard')) {
      // Trigger a custom event for hash changes
      window.dispatchEvent(new CustomEvent('hashchange', {
        detail: { hash: url.split('#')[1] }
      }));
    }
    return originalReplaceState.apply(history, arguments);
  };
  
  // Listen for hash changes
  window.addEventListener('hashchange', function(event) {
    const hash = window.location.hash;
    if (hash === '#/dashboard') {
      // Navigate to dashboard
      if (window.flutter_inappwebview) {
        window.flutter_inappwebview.callHandler('navigateToDashboard');
      } else {
        // For regular web, we'll handle this in Flutter
        window.dispatchEvent(new CustomEvent('navigateToDashboard'));
      }
    }
  });
  
  // Check initial hash on page load
  window.addEventListener('load', function() {
    const hash = window.location.hash;
    if (hash === '#/dashboard') {
      window.dispatchEvent(new CustomEvent('navigateToDashboard'));
    }
  });
})();


