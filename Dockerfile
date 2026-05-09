FROM alpine:latest

# تثبيت خادم SSH وأداة التنزيل والباش
RUN apk add --no-cache openssh-server bash curl

# إعداد المجلدات الضرورية لخادم SSH وتوليد المفاتيح
RUN mkdir -p /var/run/sshd && \
    ssh-keygen -A

# إعداد كلمة مرور المستخدم root (يمكنك تغيير rahimdx123 لأي كلمة أخرى)
RUN echo 'root:rahimdx123' | chpasswd

# تعديل إعدادات SSH للسماح بدخول الجذر وبالكلمة السرية عبر المنفذ الداخلي 22
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# تحميل أداة wstunnel (الإصدار المستقر) للربط وتحويل الـ WebSocket لـ SSH
RUN curl -L https://github.com/erebe/wstunnel/releases/download/v1.1.0/wstunnel_1.1.0_linux_amd64.tar.gz | tar xz -C /usr/local/bin/

# إخبار Cloud Run أننا سنستخدم المنفذ 8080
EXPOSE 8080

# تشغيل خادم SSH ثم تشغيل wstunnel ليعمل كـ "جسر" بين جوجل وبين الـ SSH
# سيقوم باستقبال الاتصال على 8080 ويحوله داخلياً للمنفذ 22
CMD /usr/sbin/sshd && wstunnel --server ws://0.0.0.0:8080 --proxyTo 127.0.0.1:22
