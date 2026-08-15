/**
 * Cestani Marketing & Gateway Interaction Handler
 */
document.addEventListener('DOMContentLoaded', () => {
  const tokenForm = document.getElementById('quick-token-form');
  const tokenInput = document.getElementById('quick-token-input');
  
  if (tokenForm && tokenInput) {
    tokenForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const token = tokenInput.value.trim();
      if (!token) {
        tokenInput.focus();
        return;
      }
      
      // Determine destination portal (app.cestani.com or current host in dev)
      const currentHost = window.location.hostname;
      let appBaseUrl = 'https://app.cestani.com';
      if (currentHost.includes('dev.cestani.com')) {
        appBaseUrl = 'https://app-dev.cestani.com';
      }
      
      // Redirect to the generic single-use link-code entry (survey, poll, ballot, or evaluation)
      window.location.href = `${appBaseUrl}/r/${encodeURIComponent(token)}`;
    });
  }
});
