#!/bin/bash

echo "  Запуск TaskFlow приложения..."
echo ""

# Проверяем статус подов
echo "  Статус сервисов:"
kubectl get pods -n taskflow --no-headers | grep -E "(Running|Ready)" | wc -l | xargs echo "Работающих сервисов:"

echo ""
echo "  Доступные URL:"
echo "   Основное приложение: http://127.0.0.1:5173"
echo "   Прямой доступ к API: http://127.0.0.1:8080 (если настроен port-forward)"
echo ""

# Проверяем, работает ли port-forward для frontend
if curl -s http://127.0.0.1:5173 > /dev/null; then
    echo "Frontend доступен на http://127.0.0.1:5173"
    echo ""
    echo "Откройте в браузере: http://127.0.0.1:5173"
else
    echo "Frontend недоступен. Запускаем port-forward..."
    kubectl port-forward -n taskflow svc/frontend 5173:5173 &
    echo "Port-forward запущен. Попробуйте через несколько секунд."
fi

echo ""
echo "   Полезные команды:"
echo "   kubectl get pods -n taskflow          # Статус подов"
echo "   kubectl logs -n taskflow <pod-name>   # Логи сервиса"
echo "   kubectl port-forward -n taskflow svc/frontend 5173:5173  # Прямой доступ"
