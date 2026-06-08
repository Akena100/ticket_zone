# Ticket Zone

Ticket Zone is a modern Flutter application for buying and managing event tickets.

## Overview

Ticket Zone allows users to browse events, purchase tickets, and receive a unique QR code for each ticket. Event organizers can scan these QR codes at the entrance to validate tickets, ensuring a smooth and secure entry process.

## Features

- Browse and search for upcoming events (concerts, sports, theatre, festivals, and more)
- Purchase tickets securely within the app
- Instantly receive a QR code for each purchased ticket
- Event owners can scan QR codes at the entrance to validate tickets
- Visually appealing and user-friendly interface

## Technologies Used

- **Flutter**: For building cross-platform mobile applications
- **Firebase Authentication**: User sign-up, login, and authentication
- **Cloud Firestore**: Real-time database for storing events, tickets, and user data
- **Firebase Storage**: For storing images and other media
- **Firebase Messaging**: Push notifications
- **QR Flutter**: QR code generation for tickets
- **Provider**: State management
- **Flutter Local Notifications**: Local notification support
- **Google Sign-In**: Social login
- **Image Picker**: Image selection from device
- **Intl**: Internationalization and formatting

## Project Structure

```
lib/
  main.dart                # App entry point
  model/                   # Data models (event, ticket, user, etc.)
    event.dart
    notification.dart
    order.dart
    payment.dart
    repository.dart
    review.dart
    ticket_type.dart
    ticket.dart
    user.dart
  screens/                 # App screens/pages (UI)
    home.dart
  widgets/                 # Reusable UI components
assets/                    # Images, fonts, and other assets
```

- `android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/`: Platform-specific code and configuration
- `pubspec.yaml`: Project dependencies and assets
- `README.md`: Project documentation

## Best Practices

- Use strong and unique passwords for user accounts.
- Never share your QR code or ticket details with others.
- Only purchase tickets through the official Ticket Zone app or website.
- Keep your app updated to the latest version for new features and security patches.
- Event organizers should verify tickets by scanning QR codes using the official Ticket Zone scanner.
- Contact support if you encounter suspicious activity or issues with your tickets.

