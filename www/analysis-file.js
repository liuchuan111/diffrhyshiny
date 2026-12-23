Shiny.addCustomMessageHandler('download-analysis-file', function (shouldDownload) {
  if (!shouldDownload) return;
  const link = document.getElementById('download_analysis_file');
  if (link && link.getAttribute('href')) link.click();
});

// Submit the checked methods with the start event, not as a separate input update.
document.addEventListener('click', function (event) {
  if (!event.target.closest('#run_batch_methods')) return;
  const methods = Array.from(document.querySelectorAll('#batch_methods input:checked'),
    function (input) { return input.value; });
  Shiny.setInputValue('run_batch_request', { methods: methods }, { priority: 'event' });
});