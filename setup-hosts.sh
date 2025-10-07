#!/bin/bash

# Скрипт для настройки локальных доменов TaskFlow
# Запустите с sudo: sudo ./setup-hosts.sh

INGRESS_IP="127.0.0.1"

echo "Настройка локальных доменов для TaskFlow..."

# Проверяем, есть ли уже записи
if grep -q "taskflow.local" /etc/hosts; then
    echo "Записи TaskFlow уже существуют в /etc/hosts"
    echo "Текущие записи:"
    grep "taskflow.local" /etc/hosts
    echo ""
    echo "Обновляем IP адреса на $INGRESS_IP..."
    
    # Удаляем старые записи
    sed -i '' '/taskflow.local/d' /etc/hosts
    sed -i '' '/dev.taskflow.local/d' /etc/hosts  
    sed -i '' '/mail.taskflow.local/d' /etc/hosts
    
    # Добавляем новые записи
    echo "" >> /etc/hosts
    echo "# TaskFlow local domains" >> /etc/hosts
    echo "$INGRESS_IP taskflow.local" >> /etc/hosts
    echo "$INGRESS_IP dev.taskflow.local" >> /etc/hosts
    echo "$INGRESS_IP mail.taskflow.local" >> /etc/hosts
    echo "Записи обновлены успешно!"
else
    echo "Добавляем записи в /etc/hosts..."
    echo "" >> /etc/hosts
    echo "# TaskFlow local domains" >> /etc/hosts
    echo "$INGRESS_IP taskflow.local" >> /etc/hosts
    echo "$INGRESS_IP dev.taskflow.local" >> /etc/hosts
    echo "$INGRESS_IP mail.taskflow.local" >> /etc/hosts
    echo "Записи добавлены успешно!"
fi

echo ""
echo "Теперь вы можете открыть:"
echo "🌐 Основное приложение: http://taskflow.local"
echo "📊 Kibana (логи): http://dev.taskflow.local"
echo "📧 MailHog (почта): http://mail.taskflow.local"
