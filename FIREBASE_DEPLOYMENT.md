# 🚀 Firebase Deployment Guide

**Quick deployment guide for Firebase services**

---

## 📋 Prerequisites

### 1. Install Firebase CLI
```bash
npm install -g firebase-tools
```

### 2. Login to Firebase
```bash
firebase login
```

---

## 🔧 Initial Setup

### 1. Update Project ID
Edit `firebase/.firebaserc`:
```json
{
  "projects": {
    "default": "your-actual-project-id"
  }
}
```

**Apna project ID kaise find kare:**
1. Firebase Console open karo
2. Project Settings → General
3. "Project ID" copy karo

---

## 📤 Deploy Commands

### Deploy Everything:
```bash
cd firebase
firebase deploy
```

### Deploy Specific Services:

#### Firestore Rules Only:
```bash
firebase deploy --only firestore:rules
```

#### Firestore Indexes Only:
```bash
firebase deploy --only firestore:indexes
```

#### Storage Rules Only:
```bash
firebase deploy --only storage:rules
```

#### All Firestore (Rules + Indexes):
```bash
firebase deploy --only firestore
```

---

## ✅ Verification

### Check Deployment Status:
```bash
firebase deploy --only firestore:rules --dry-run
```

### View Current Rules:
```bash
# Firestore
firebase firestore:rules get

# Storage
firebase storage:rules get
```

---

## 🎯 Quick Deployment Steps

### Step 1: Update Project ID
```bash
# Edit firebase/.firebaserc
# Replace "YOUR_PROJECT_ID" with your actual project ID
```

### Step 2: Deploy Rules
```bash
cd firebase
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

### Step 3: Deploy Indexes
```bash
firebase deploy --only firestore:indexes
```

### Step 4: Verify
```bash
# Check Firebase Console
# Firestore → Rules tab
# Storage → Rules tab
# Firestore → Indexes tab
```

---

## 📁 Files Structure

```
firebase/
├── .firebaserc          # Project configuration
├── firebase.json        # Firebase services config
├── firestore.rules      # Firestore security rules
├── firestore.indexes.json  # Firestore indexes
└── storage.rules        # Storage security rules
```

---

## 🔍 Troubleshooting

### Error: "Project not found"
**Solution:** Update `.firebaserc` with correct project ID

### Error: "Permission denied"
**Solution:** Run `firebase login` again

### Error: "Rules syntax error"
**Solution:** Check rules file for syntax errors

---

## 📚 What's Included

### Firestore Rules:
- ✅ User data protection
- ✅ Study rooms access control
- ✅ Tasks & focus sessions security
- ✅ Goals & achievements protection

### Storage Rules:
- ✅ Profile pictures (5MB limit)
- ✅ User documents (10MB limit)
- ✅ Study room attachments
- ✅ Session recordings

### Firestore Indexes:
- ✅ Focus sessions by date
- ✅ Study rooms by active status
- ✅ Tasks by completion status
- ✅ Goals by target date

---

**Status:** 🚀 Ready to Deploy  
**Time:** 2-3 minutes  

**Ab deploy karo! 🔥**
