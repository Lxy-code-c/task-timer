#!/bin/bash
export JAVA_HOME=/home/user/jdk-17.0.13+11
export PATH=$JAVA_HOME/bin:$PATH
set -e
SDK=/home/user/android-sdk
BT=$SDK/build-tools/34.0.0
PLATFORM=$SDK/platforms/android-34/android.jar
SRC=/home/user/apk-build/src
OUT=/home/user/apk-build/out
rm -rf $OUT && mkdir -p $OUT/gen $OUT/classes

echo "[1/6] 编译资源"
$BT/aapt2 compile --dir $SRC/res -o $OUT/res.zip

echo "[2/6] 链接资源与清单"
$BT/aapt2 link -o $OUT/base.apk \
  -I $PLATFORM \
  --manifest $SRC/AndroidManifest.xml \
  -A $SRC/assets \
  --java $OUT/gen \
  --min-sdk-version 23 --target-sdk-version 34 \
  $OUT/res.zip

echo "[3/6] 编译 Java"
javac -encoding UTF-8 -source 8 -target 8 \
  -bootclasspath $PLATFORM -classpath $PLATFORM \
  -d $OUT/classes \
  $OUT/gen/app/timer/R.java \
  $SRC/java/app/timer/MainActivity.java

echo "[4/6] 生成 dex"
$BT/d8 --lib $PLATFORM --min-api 23 --output $OUT $OUT/classes/app/timer/*.class

echo "[5/6] 打包 dex"
cd $OUT && zip -q -j base.apk classes.dex && cd - >/dev/null

echo "[6/6] 对齐 + 签名"
$BT/zipalign -f 4 $OUT/base.apk $OUT/aligned.apk
if [ ! -f /home/user/apk-build/dbg.keystore ]; then
  keytool -genkeypair -v -keystore /home/user/apk-build/dbg.keystore -storepass android -keypass android \
    -alias dbg -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Timer, OU=App, O=App, L=CN, S=CN, C=CN" >/dev/null 2>&1
fi
$BT/apksigner sign --ks /home/user/apk-build/dbg.keystore --ks-pass pass:android --key-pass pass:android \
  --out "$1" $OUT/aligned.apk
$BT/apksigner verify --print-certs "$1" | head -2
ls -lh "$1"
