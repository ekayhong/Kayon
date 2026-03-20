// ARCHITECTURE DE LA GESTION DES PIÈCES (RoomDetails)
// ===================================================
// 
// 📋 Vue d'ensemble
// Cette architecture implémente la saisie, modification et suppression des pièces
// lors de la création/modification d'une propriété immobilière.
//
// 🏗️ Structure des fichiers
// ├── presentation/
// │   ├── property_form_screen.dart (écran principal)
// │   ├── property_stepper_widget.dart (orchestrateur du stepper)
// │   ├── step_rooms.dart (4ème étape)
// │   └── widgets/rooms/
// │       ├── property_room_card.dart (affichage d'une pièce)
// │       ├── property_room_form.dart (formulaire modal)
// │       └── property_room_list_widget.dart (gestion de la liste)
// └── domain/entities/
//     └── property.dart (entité PropertyRoom)
//
// 🔄 Flux de données
// 1. PropertyFormScreen maintient l'état _roomDetails (List<PropertyRoom>)
// 2. PropertyStepperWidget reçoit roomDetails et onRoomsChanged en paramètres
// 3. StepRooms affiche la 4ème étape avec PropertyRoomListWidget
// 4. PropertyRoomListWidget gère:
//    - L'affichage de la liste via PropertyRoomCard (x N)
//    - L'ajout de pièce via PropertyRoomForm (modal)
//    - La modification via PropertyRoomForm (modal)
//    - La suppression via dialogs de confirmation
// 5. Lors de la sauvegarde, _roomDetails est inclus dans la Property
//
// 🎯 Points clés
//
// ✅ Composants réutilisables et maintenables
// - PropertyRoomCard: Composant stateless pour afficher 1 pièce
// - PropertyRoomForm: Formulaire complet avec validation
// - PropertyRoomListWidget: Orchestre la liste + modal
// - StepRooms: Enveloppe pour intégration au stepper
//
// ✅ Gestion d'état simple et efficace
// - setState() pour mettre à jour la liste
// - Callbacks pour notifier le parent
// - Initialisation complète en mode édition
//
// ✅ UX cohérente
// - Affichage du nombre de pièces et surface totale
// - Messages de confirmation (création/modification/suppression)
// - Validation des champs (nom, surface, description)
// - Icônes pour chaque action
//
// 📝 Champs PropertyRoom
// - name (String) *: Nom de la pièce (obligatoire)
// - surface (double) *: Surface en m² (obligatoire, > 0)
// - description (String?): Notes libres (optionnel, max 200 car)
// - features (Map): Extensible pour futures données
//
// 🔌 Intégration au backend
// Lors de la création/modification d'une Property:
// - roomDetails: List<PropertyRoom> est envoyé au backend
// - Le backend stocke cela dans MongoDB.roomDetails
// - En édition, les roomDetails sont chargés et pré-remplis
//
// 🚀 Futures améliorations
// - Drag & drop pour réordonner les pièces
// - Photographies par pièce
// - Export PDF avec photos
// - Tri/filtrage des pièces
// - Fermetures de chauffage par pièce
// - Features configurables (luminosité, exposition, etc.)
//
// 💡 Notes de maintenance
// - Les composants utilisent des contrôleurs de texte mais ne les stockent pas
// - Les validations sont côté frontend (dupliquées)
// - Les modales bottom-sheet permettent une meilleure UX mobile
// - Les messages SnackBar confirment chaque action
