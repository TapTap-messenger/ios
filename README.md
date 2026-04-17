# 🚀 **TapTap Messenger – iOS**

![Platform](https://img.shields.io/badge/Platform-iOS-lightgrey)
![Language](https://img.shields.io/badge/Language-Swift-orange)
![Architecture](https://img.shields.io/badge/Architecture-MVVM-blue)
![Realtime](https://img.shields.io/badge/Realtime-WebRTC%20%7C%20LiveKit-red)
![Status](https://img.shields.io/badge/Status-Active%20Development-yellow)

**TapTap Messenger (iOS)** is a next-generation secure messaging platform that combines **private communication**, **Web3 capabilities**, and **community engagement tools** in one powerful mobile application.

Built for users who value **privacy**, **independence**, and **decentralized communication**, TapTap goes beyond traditional chat apps by integrating encrypted messaging, crypto wallets, group communities, and real-time audio/video communication.

---

## 📑 **Table of Contents**

* [📌 Project Status](#-project-status)
* [📱 Overview](#-overview)
* [✨ Core Features](#-core-features)
* [👤 Perfect For](#-perfect-for)
* [🏗️ Architecture](#️-architecture)
* [🧰 Tech Stack](#-tech-stack)
* [📦 Dependencies](#-dependencies)
* [📂 Project Structure](#-project-structure)
* [📱 Device Requirements](#-device-requirements)
* [⚙️ Requirements](#️-requirements)
* [📥 Getting Started](#-getting-started-open-source-setup)
* [🆕 Open Source Environment Setup](#-open-source-environment-setup-important)
* [🔑 Environment Setup](#-environment-setup)
* [🧠 Engineering Notes](#-engineering-notes)
* [🗄️ Local Data & Settings](#️-local-data--settings)
* [🔥 Real-Time Communication Stack](#-real-time-communication-stack)
* [⚠️ Known Limitations](#️-known-limitations)
* [🧪 Testing](#-testing)
* [🤝 Contributing](#-contributing)
* [🔐 Security Notice](#-security-notice)
* [📧 Support & Feedback](#-support--feedback)
* [👨‍💻 Maintainers](#-maintainers)
* [📜 License](#-license)

---

## 📌 **Project Status**

⚠️ **Active Development**  
Features, APIs, and architecture may evolve over time as the platform grows.

---

## 📱 **Overview**

TapTap Messenger is a secure, modern iOS application designed around three core ideas:

* 🔒 **Privacy-First Communication**
* 🌐 **Decentralized & Web3-Ready Ecosystem**
* 👥 **Real-Time Social Engagement**

The app enables users to communicate, share, collaborate, and transact — all from one unified platform.

---

## ✨ **Core Features**

### 🔐 End-to-End Encrypted Messaging

* Private one-to-one chats
* Secure message transport
* Decentralized communication model
* No ads, no tracking, no data resale

### 👥 Group Messaging & Communities

* Real-time group chats
* Community discussions around public posts
* Scalable architecture for large groups

### 📞 Real-Time Calls (WebRTC + LiveKit)

* WebRTC-based low-latency communication
* Audio calls (1-to-1 & group)
* Video calls (1-to-1 & group)
* LiveKit integration for reliable media streaming

### 🌍 Instant Translation

* Built-in automatic translation
* Removes language barriers globally

### 💰 Built-in Decentralized Wallet

* Automatic wallet creation for every user
* Supported tokens:

```
IGSC • USDT • BNB • XRP • SOL • ETH
```

* Secure crypto asset management

### 🧾 Public Posts & Social Feed

* Share public content
* Real-time discussion threads
* Community engagement tools

### 🔒 Privacy by Design

* User data stays on device
* No analytics-based tracking or resale
* Identity & digital assets protected

---

## 👤 **Perfect For**

* Web3 Communities
* Crypto Enthusiasts
* Privacy-Conscious Users
* Global Teams & Digital Nomads

---

## 🏗️ **Architecture**

```
MVVM Architecture
│
├── UI Layer (ViewControllers / Views)
├── ViewModel Layer
├── Repository Layer
├── Data Sources
│   ├── Remote APIs
│   └── Local Storage
```

### Design Principles

* Clean separation of concerns
* Lifecycle-aware components
* Reactive data flow
* Scalable modular structure

---

## 🧰 **Tech Stack**

### Language

* Swift

### Architecture

* MVVM
* Repository Pattern

### Real-Time Communication

* WebRTC
* Socket.IO
* LiveKit (Audio / Video Calls)

### Networking

* URLSession
* Socket.IO Client

### Local Storage

* iOS local persistence
* Secure storage
* Settings data management

### Security & Crypto

* web3swift
* swift-sodium
* wallet-core

### Firebase

* Crashlytics

### Media & UI

* SDWebImage
* Kingfisher
* SkeletonView
* SnapKit
* SKPhotoBrowser
* Cosmos Rating

---

## 📦 **Dependencies**

### CocoaPods

```ruby
pod 'IQKeyboardManagerSwift'
pod 'DropDown'
pod 'CountryPickerView'
pod 'SDWebImage'
pod 'MBProgressHUD'
pod 'SwiftMessages'
pod 'Cosmos'
pod 'Kingfisher', '~> 7.6.1'
pod 'SkeletonView'
pod 'SKPhotoBrowser'
pod "collection-view-layouts/InstagramLayout"
pod 'DSWaveformImage', '~> 6.1'
pod 'OnlyPictures'
pod 'SnapKit'
pod 'GrowingTextView', '0.7.2'
pod 'MercariQRScanner'
pod 'Firebase/Crashlytics'
pod 'web3swift'
pod 'QCropper'
pod 'IQAudioRecorderController'
pod 'GoogleWebRTC'
```

---

### Swift Package Manager (SPM)

* https://github.com/AgoraIO/AgoraRtm_iOS
* https://github.com/aws-amplify/aws-sdk-ios-spm
* https://github.com/livekit/client-sdk-swift
* https://github.com/ikhaled-ali/EmojisReactionKit
* https://github.com/ephread/Instructions
* https://github.com/izyumkin/MCEmojiPicker
* https://github.com/socketio/socket.io-client-swift
* https://github.com/p2p-org/solana-swift.git
* https://github.com/jedisct1/swift-sodium
* https://github.com/trustwallet/wallet-core

---

## 📂 **Project Structure**

```
TapTapMessenger-iOS/
│
├── App & Workspace
│ ├── TapTap.xcodeproj
│ └── TapTap.xcworkspace
│
├── Frameworks
│ └── TapTapChat.xcframework/
│
├── Extensions
│ └── TapTapShareExtension/
│
├── Modules / Features
│ └── TapTap/
│
├── Dependencies
│ ├── Podfile
│ └── Podfile.lock
│
├── Config
│ └── .gitignore
│
├── LICENSE
└── README.md
```

---

## 📱 **Device Requirements**

* iOS 15.0+
* Real device recommended for WebRTC calls

---

## ⚙️ **Requirements**

* Xcode (Latest Recommended)
* Swift 5+
* CocoaPods
* Swift Package Manager

---

## 📥 **Getting Started (Open Source Setup)**

### 1️⃣ Clone Repository

```bash
git clone <repository-url>
cd TapTapMessenger-iOS
```

### 2️⃣ Install Pods

```bash
pod install
```

### 3️⃣ Open Workspace

Open `.xcworkspace` file

### 4️⃣ Configure Local Environment (IMPORTANT ⚠️)

See **Open Source Environment Setup** section below.

### 5️⃣ Run Application

* Select device or simulator
* Press ▶ Run

---

## 🆕 🔑 **Open Source Environment Setup (IMPORTANT)**

This repository has been prepared for open-source release.  
All **sensitive information (tokens, credentials, secrets)** has been removed intentionally.

To successfully build and run the project, you must configure certain values locally.

---

## 📂 1. Required Local Configuration Files

### 🔸 Local App Configuration (REQUIRED)

You must provide your own local configuration for development.

Recommended approach:
- Create a local `Config.plist` or `Environment.xcconfig`
- Store all non-public values there
- Do not commit these files to the repository

Typical values that may need to be configured locally include:

```
API_BASE_URL=YOUR_BACKEND_URL
LIVEKIT_URL=YOUR_LIVEKIT_URL
XIRSYS_URL=YOUR_TURN_OR_ICE_CONFIG_URL
FIREBASE_ENABLED=true/false
```

---

### 🔸 Firebase Configuration

Add your Firebase configuration file:

```
GoogleService-Info.plist
```

Place it inside the app target.

---

## 🔐 2. Secrets Intentionally NOT Included

* API Bearer Tokens
* Backend credentials
* Private API keys
* Security / encryption keys

Example:

```swift
let BEARER_TOKEN = "YOUR_TOKEN_HERE"
```

---

## 🧩 OSS Build Notes

This repository is intended to reflect the real client architecture while excluding sensitive values.

**What stays unchanged:**
- Real API base URLs and endpoint structure  
- Real networking flow  
- Real-time communication integrations  

**What is removed or replaced:**
- Tokens  
- Credentials  
- Private configuration values  
- Service-specific secrets  

Some features may require your own local or staging backend/services to function during development.

---

## ⚠️ 3. Features That Will NOT Work Without Credentials

### ❌ Crypto & Wallet Features

* Wallet balance APIs
* Token transfers
* Swap functionality
* Buy crypto

### ❌ Secure API Communication

* Authenticated requests will fail

### ❌ Firebase Features

* Crashlytics / notifications limited

### ⚠️ Real-Time Features

* Calls may not work without backend setup

---

## 🍏 4. iOS-Specific Notes

* No GitHub authentication required for wallet-core
* All dependencies are publicly accessible
* No additional token setup required

---

## 🔑 **Environment Setup**

Before running:

* Configure Firebase
* Setup backend API endpoints
* Setup LiveKit / WebRTC signaling
* Configure wallet services

---

## ⚙️ Application & Configuration (iOS)

### App Lifecycle & Initialization

* AppDelegate

### Responsibilities:

* Initialize AWS Translation
* FireBase configure
* Socket Management 
* Voip Handling
* APNs Handling

### AppConstant
* Central place for:
   - API & Socket URLs
   - Image URLs
   - AWS Credential
   - API Endpoints
   - Crypto URLs
   
* Keeps all static configuration values used across the app

* Use environment-based configurations like .xcconfig, Info.plist, or secure storage (Keychain) instead of hardcoding constants


🌐 AWS Configuration (Real-Time Translation)

* This app uses AWS services for real-time translation. To enable this feature, you must provide your own AWS credentials.
🔑 Required Keys in Constant.swift file:
   - AWS_ACCESS_KEY_ID
   - AWS_SECRET_ACCESS_KEY


## 🧠 **Engineering Notes**

### Performance

* Efficient media loading
* Optimized realtime communication
* Memory-safe architecture

### Security

* Encryption layer integrated
* Wallet secrets protected
* Secure local storage

### Stability

* Firebase Crashlytics monitoring
* Call reliability fallback handling

---

## 🗄️ **Local Data & Settings**

* Persistent local storage
* User settings management
* Clear-data option inside app settings

---

## 🔥 **Real-Time Communication Stack**

```
Messaging   → WebRTC
Chat Media  → Encrypted MailBox
Voice/Video → LiveKit
```

---

## ⚠️ **Known Limitations**

* Backend required
* Wallet features require credentials
* Requires stable internet

---

## 🤝 **Contributing**

1. Fork the repository  
2. Create a feature branch  
3. Commit your changes  
4. Push the branch  
5. Open a Pull Request  

---

## 🔐 **Security Notice**

Never commit:

* API keys  
* Wallet secrets  
* Private credentials  

Use secure environment configuration.

---

## 📧 **Support & Feedback**

support@taptap.app

---

## 👨‍💻 **Maintainers**

**TapTap Messenger Team**

---

## 📜 **License**

This project is open source.  
See the LICENSE file for the applicable terms.
