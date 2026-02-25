#!/bin/bash

echo "==================================="
echo "Getting SHA-1 Certificate Fingerprint"
echo "==================================="
echo ""

cd android

echo "Running gradlew signingReport..."
echo ""

./gradlew signingReport | grep -A 5 "Variant: debug" | grep "SHA-1"

echo ""
echo "==================================="
echo "Copy the SHA-1 value above and add it to Firebase Console"
echo "Firebase Console: https://console.firebase.google.com/project/studyspace-4cd80/settings/general"
echo "==================================="
