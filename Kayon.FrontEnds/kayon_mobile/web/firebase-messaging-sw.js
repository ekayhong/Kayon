importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

// Firebase configuration
const firebaseConfig = {
  apiKey: "REPLACE_ME_FIREBASE_API_KEY",
  authDomain: "kayon-536a2.firebaseapp.com",
  projectId: "kayon-536a2",
  storageBucket: "kayon-536a2.firebasestorage.app",
  messagingSenderId: "1021814915289",
  appId: "1:1021814915289:web:placeholder"
};

// Initialize Firebase
firebase.initializeApp(firebaseConfig);

// Retrieve Firebase Messaging instance
const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  
  // Handle data-only messages
  if (!payload.notification) {
    console.log('[firebase-messaging-sw.js] Data-only message received');
    return;
  }
  
  const notificationTitle = payload.notification.title || 'Notification';
  const notificationOptions = {
    body: payload.notification.body || '',
    icon: '/icons/Icon-192.png'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
