# المرحلة الأولى: تجهيز بيئة فلاتر وبناء التطبيق
FROM ubuntu:22.04 AS build-env

# تثبيت الحزم والأدوات الأساسية
RUN apt-get update && \
    apt-get install -y curl git wget unzip libgconf-2-4 gdb libstdc++6 libglu1-mesa fonts-droid-fallback python3 && \
    apt-get clean

# تحميل حزمة فلاتر
RUN git clone https://github.com/flutter/flutter.git -b stable /usr/local/flutter
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# تفعيل دعم الويب
RUN flutter config --enable-web

# إنشاء مجلد ونسخ كل ملفات المستودع إليه
RUN mkdir /app/
COPY . /app/

# --- الخطوة السحرية ---
# البحث عن ملف pubspec.yaml تلقائياً، الدخول لمجلده، بناء التطبيق، ثم نقل النتيجة لمسار موحد
RUN WORKDIR_PATH=$(dirname $(find /app -name pubspec.yaml | head -n 1)) && \
    cd $WORKDIR_PATH && \
    flutter build web && \
    cp -r build/web /app/web_output

# المرحلة الثانية: تشغيل التطبيق باستخدام Nginx
FROM nginx:alpine

# نسخ الملفات النهائية من المجلد الموحد إلى الخادم
COPY --from=build-env /app/web_output /usr/share/nginx/html

# تحديد المنفذ
EXPOSE 80

# أمر تشغيل الخادم
CMD ["nginx", "-g", "daemon off;"]
