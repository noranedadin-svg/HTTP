FROM alpine:latest

# تثبيت خادم SSH وأداة wstunnel والباش
RUN apk add --no-cache openssh-server bash curl

# إعداد خادم SSH وتوليد مفاتيح التشفير
RUN mkdir -p /var/run/sshd && \
    ssh-keygen -A

# إعداد المستخدم بكلمة السر التي وجدتها (893760)
RUN echo 'rahimdx:rahimdx619' | chpasswd

# السماح بدخول الجذر وتفعيل الكلمة السرية
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# تحميل أداة wstunnel لربط البايلود بالـ SSH
RUN curl -L https://github.com/erebe/wstunnel/releases/download/v1.1.0/wstunnel_1.1.0_linux_amd64.tar.gz | tar xz -C /usr/local/bin/

# منفذ Google Cloud Run الافتراضي
EXPOSE 8080

# تشغيل خادم SSH وتحويل حركة الـ WebSocket من 8080 إلى 22
CMD /usr/sbin/sshd && wstunnel --server ws://0.0.0.0:8080 --proxyTo 127.0.0.1:22
