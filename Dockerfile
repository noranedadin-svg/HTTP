FROM alpine:latest

# تثبيت الأدوات الضرورية
RUN apk add --no-cache openssh-server bash curl

# إعداد خادم SSH ومجلد التشغيل
RUN mkdir -p /var/run/sshd && \
    ssh-keygen -A

# ضبط كلمة السر (893760) وتفعيل دخول الجذر
RUN echo 'rahimdx:rahimdx619' | chpasswd && \
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# تحميل أداة wstunnel (هذا الإصدار متوافق جداً مع Cloud Run)
RUN curl -L https://github.com/erebe/wstunnel/releases/download/v1.1.0/wstunnel_1.1.0_linux_amd64.tar.gz | tar xz -C /usr/local/bin/

# منفذ الحاوية الذي يطلبه Google Cloud
EXPOSE 8080

# تشغيل SSH ثم الجسر (wstunnel) ليستقبل WebSocket على 8080 ويحوله لـ SSH داخلي (22)
CMD /usr/sbin/sshd && wstunnel --server ws://0.0.0.0:8080 --proxyTo 127.0.0.1:22
