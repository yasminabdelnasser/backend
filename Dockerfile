# استخدام نسخة بايثون مستقرة متوافقة مع مايكروسوفت
FROM python:3.10-slim-bookworm

# تسطيب أدوات النظام، وتحميل مفتاح الأمان في المسار الإجباري لمايكروسوفت
RUN apt-get update && apt-get install -y curl gnupg unixodbc-dev g++ \
    && curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /usr/share/keyrings/microsoft-prod.gpg \
    && curl -fsSL https://packages.microsoft.com/config/debian/12/prod.list > /etc/apt/sources.list.d/mssql-release.list \
    && apt-get update \
    && ACCEPT_EULA=Y apt-get install -y msodbcsql17 \
    && rm -rf /var/lib/apt/lists/*

# إنشاء مستخدم عادي بصلاحيات آمنة (مطلوب في Hugging Face)
RUN useradd -m -u 1000 user
USER user
ENV PATH="/home/user/.local/bin:$PATH"

# تحديد مجلد العمل
WORKDIR /app

# نسخ ملفات المكتبات وتسطيبها
COPY --chown=user:user requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# نسخ باقي ملفات المشروع
COPY --chown=user:user . .

# فتح البورت المطلوب للمنصة
EXPOSE 7860

# أمر التشغيل الأساسي
CMD ["gunicorn", "-b", "0.0.0.0:7860", "app:app"]