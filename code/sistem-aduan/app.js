// Show the version in the footer. version.txt is created by the build job.
fetch('version.txt', { cache: 'no-store' })
  .then(function (response) {
    return response.ok ? response.text() : 'dev';
  })
  .then(function (text) {
    document.getElementById('versi').textContent = text.trim();
  })
  .catch(function () {
    document.getElementById('versi').textContent = 'dev';
  });

// Simple form validation. Nothing is sent anywhere: this is a lab app.
document.getElementById('borang-aduan').addEventListener('submit', function (event) {
  event.preventDefault();
  var mesej = document.getElementById('mesej');
  var wajib = ['nama', 'emel', 'kategori', 'aduan'];
  var kosong = wajib.filter(function (id) {
    return document.getElementById(id).value.trim() === '';
  });

  if (kosong.length > 0) {
    mesej.className = 'ralat';
    mesej.textContent = 'Sila lengkapkan semua ruangan.';
    return;
  }

  var emel = document.getElementById('emel').value.trim();
  if (emel.indexOf('@') < 1) {
    mesej.className = 'ralat';
    mesej.textContent = 'Alamat e-mel tidak sah.';
    return;
  }

  mesej.className = 'berjaya';
  mesej.textContent = 'Terima kasih. Aduan anda telah diterima.';
  this.reset();
});
