FROM alpine:latest

# تثبيت الأدوات اللازمة
RUN apk add --no-cache openssh-server bash curl

# إعداد خادم SSH ومجلد التشغيل
RUN mkdir -p /var/run/sshd && \
    ssh-keygen -A

# إعداد المستخدم (تأكد من مطابقة هذه البيانات في التطبيق لاحقاً)
RUN echo 'rahimdx:rahimdx619' | chpasswd

# إعدادات الدخول
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# تحميل أداة الربط (wstunnel) لتعمل كجسر للبايلود
RUN curl -L https://github.com/erebe/wstunnel/releases/download/v1.1.0/wstunnel_1.1.0_linux_amd64.tar.gz | tar xz -C /usr/local/bin/

# Cloud Run يستمع على 8080
EXPOSE 8080

# تشغيل السيرفر ليقبل الـ WebSocket على المسار /app3 (كما في البايلود الخاص بك)
CMD /usr/sbin/sshd && wstunnel --server ws://0.0.0.0:8080 --proxyTo 127.0.0.1:22
