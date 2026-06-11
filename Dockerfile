# المرحلة الأولى: تجهيز بيئة فلاتر وبناء التطبيق
FROM ubuntu:22.04 AS build-env

# تثبيت الحزم والأدوات الأساسية
RUN apt-get update && \
    apt-get install -y curl git wget unzip libgconf-2-4 gdb libstdc++6 libglu1-mesa fonts-droid-fallback python3 && \
    apt-get clean

# تحميل حزمة فلاتر (النسخة المستقرة مباشرة لتسريع البناء)
RUN git clone https://github.com/flutter/flutter.git -b stable /usr/local/flutter
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# تفعيل دعم الويب
RUN flutter config --enable-web

# نسخ كل ملفات المستودع إلى مجلد app
RUN mkdir /app/
COPY . /app/

# الدخول إلى مجلد فلاتر تحديداً قبل البناء
WORKDIR /app/flutter_app/

# تنفيذ أمر البناء
RUN flutter build web

# المرحلة الثانية: تشغيل التطبيق باستخدام Nginx
FROM nginx:alpine

# نسخ الملفات من مجلد flutter_app إلى الخادم
COPY --from=build-env /app/flutter_app/build/web /usr/share/nginx/html

# تحديد المنفذ (Port)
EXPOSE 80

# أمر تشغيل الخادم
CMD ["nginx", "-g", "daemon off;"]
