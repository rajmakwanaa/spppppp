# 🔥 Firebase Quick Reference Card

**Sabse important commands aur steps - Ek nazar mein!**

---

## 🎯 Must Do Steps (15 Minutes)

### 1. Firebase Console (Manual - 10 min)
```
✅ Authentication → Enable Email/Password
✅ Firestore → Create Database (asia-south1)
✅ Cloud Messaging → Enable
✅ Crashlytics → Enable
✅ Analytics → Verify (auto-enabled)
✅ Performance → Verify (auto-enabled)
```

### 2. Deploy Rules (Optional - 5 min)
```bash
# Install CLI
npm install -g firebase-tools

# Login
firebase login

# Update project ID in firebase/.firebaserc
# Then deploy
cd firebase
firebase deploy --only firestore:rules
```

---

## 📱 Testing Commands

### Enable Debug Mode:
```bash
# Analytics DebugView
adb shell setprop debug.firebase.analytics.app com.studyspace.app

# Disable
adb shell setprop debug.firebase.analytics.app .none.
```

### Check FCM Token:
```bash
# Run app and check console
flutter run

# Look for:
# 🔷 StudySpace ℹ️ FCM Token: [your-token]
```

### Test Notification:
```
1. Firebase Console → Cloud Messaging
2. Send test message
3. Use FCM token from console
```

---

## 🔗 Quick Links

### Firebase Console:
```
Main: https://console.firebase.google.com/
Auth: /authentication/users
Firestore: /firestore/data
Messaging: /notification
Analytics: /analytics
Crashlytics: /crashlytics
Performance: /performance
```

---

## 📊 What to Check

### After App Launch:

#### Day 1:
- [ ] Users appearing in Authentication
- [ ] Data saving in Firestore
- [ ] FCM token generated
- [ ] No crashes in Crashlytics

#### Day 2:
- [ ] Analytics events showing (24hr delay)
- [ ] Performance metrics appearing
- [ ] User engagement data

#### Week 1:
- [ ] User retention metrics
- [ ] Popular features identified
- [ ] Crash-free rate > 99%

---

## 🚨 Common Issues

### Issue: "Default FirebaseApp not initialized"
```dart
// Check main.dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### Issue: "Permission denied" in Firestore
```bash
# Deploy rules
cd firebase
firebase deploy --only firestore:rules
```

### Issue: No analytics events
```bash
# Enable DebugView
adb shell setprop debug.firebase.analytics.app com.studyspace.app

# Wait 24 hours for production data
```

---

## 📈 Success Metrics

### Good Signs:
- ✅ 0 crashes in first week
- ✅ Users completing focus sessions
- ✅ Daily active users growing
- ✅ Average session > 5 minutes
- ✅ Retention > 40% (Day 7)

### Red Flags:
- ❌ Crash rate > 1%
- ❌ Users not returning
- ❌ Session time < 2 minutes
- ❌ High uninstall rate

---

## 🎯 Priority Order

### Must Have (Day 1):
1. ✅ Authentication working
2. ✅ Firestore saving data
3. ✅ No crashes

### Should Have (Week 1):
4. ✅ Analytics tracking
5. ✅ Notifications working
6. ✅ Performance good

### Nice to Have (Month 1):
7. ✅ Storage for files
8. ✅ Advanced analytics
9. ✅ A/B testing

---

## 💡 Pro Tips

### Performance:
- Use indexes for complex queries
- Limit Firestore reads
- Cache data locally
- Optimize images

### Analytics:
- Track key user actions
- Set user properties
- Monitor funnels
- A/B test features

### Notifications:
- Don't spam users
- Personalize messages
- Test timing
- Track open rates

---

## 📞 Support

### Firebase Support:
- Docs: https://firebase.google.com/docs
- Community: https://firebase.google.com/community
- Stack Overflow: [firebase] tag

### App Issues:
- Check Crashlytics first
- Review Analytics funnels
- Monitor Performance
- Read user feedback

---

## ✅ Launch Checklist

### Pre-Launch:
- [ ] All Firebase services enabled
- [ ] Rules deployed
- [ ] Test on real device
- [ ] Analytics tracking verified
- [ ] Notifications working
- [ ] No critical bugs

### Post-Launch:
- [ ] Monitor Crashlytics daily
- [ ] Check Analytics weekly
- [ ] Review Performance monthly
- [ ] Update based on feedback
- [ ] Optimize based on data

---

**Status:** 🔥 Ready to Launch  
**Time to Setup:** 15-20 minutes  
**Difficulty:** Easy  

**Bas Firebase Console mein jao aur enable karo! 🚀**

---

**Made with ❤️ for Study Space**  
**Date:** February 25, 2026
