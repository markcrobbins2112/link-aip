document.addEventListener('click', function(event) {
  const link = event.target.closest('a');
  
  if (link && link.href) {
    // Check if the destination URL matches your target pattern
    if (link.href.startsWith('http://aip/')) {
      // Instantly block Chrome from navigating away to the dead HTTP address
      event.preventDefault();
      event.stopPropagation();
      
      // Convert the URL string to your custom protocol
      const customProtocolUrl = link.href.replace(/^http:\/\/aip\//, 'aip://');
      
      // Force Chrome to pass the custom protocol directly to the Windows Registry
      window.open(customProtocolUrl, '_self');
    }
  }
}, true); // True runs this in the capturing phase to beat other scripts
