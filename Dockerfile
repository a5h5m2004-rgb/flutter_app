# المرحلة الأولى: تجهيز بيئة فلاتر وبناء التطبيق
FROM ubuntu:22.04 AS build-env

# تثبيت الحزم والأدوات الأساسية التي يحتاجها فلاتر
RUN apt-get update && \
    apt-get install -y curl git wget unzip libgconf-2-4 gdb libstdc++6 libglu1-mesa fonts-droid-fallback python3 && \
    apt-get clean

# تحميل حزمة فلاتر
RUN git clone https://github.com/flutter/flutter.git /usr/local/flutter

# إعداد مسار فلاتر (PATH) ليتعرف عليه النظام
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# تحديث فلاتر وتفعيل دعم الويب
RUN flutter channel stable
RUN flutter upgrade
RUN flutter config --enable-web

# إنشاء مجلد للتطبيق ونسخ ملفات مشروعك إليه
RUN mkdir /app/
COPY . /app/
WORKDIR /app/

# تنفيذ أمر بناء نسخة الويب من تطبيقك
RUN flutter build web

# المرحلة الثانية: تشغيل التطبيق باستخدام خادم Nginx خفيف وسريع
FROM nginx:alpine

# نسخ الملفات التي تم بناؤها في المرحلة الأولى إلى مجلد الخادم
COPY --from=build-env /app/build/web /usr/share/nginx/html

# تحديد المنفذ (Port)
EXPOSE 80

# أمر تشغيل الخادم
CMD ["nginx", "-g", "daemon off;"]
