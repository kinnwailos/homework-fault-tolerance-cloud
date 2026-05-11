# Домашнее задание «Отказоустойчивость в облаке»

## Выполнено

- Созданы 2 ВМ через `count`.
- ВМ добавлены в `target group`.
- Создан `network load balancer` на порту `80`.
- Настроен HTTP health check на порт `80` (`/`).
- На обеих ВМ установлен и запущен `nginx`.

## Результат проверки

- Балансировщик в статусе `Active`.
- Обе ВМ в target group в статусе `Healthy`.
- По адресу `http://<external_ip_nlb>` открывается страница `Welcome to nginx!`.

## Что приложено к сдаче

1. Terraform playbook (`*.tf` файлы проекта).
[main.tf](main.tf)
[outputs.tf](outputs.tf)
[variables.tf](variables.tf)
[versions.tf](versions.tf)
2. Скриншот статуса балансировщика и целевой группы.
![alt text](screens/Screenshot_2026-05-11_13-24-05.png)
3. Скриншот страницы `Welcome to nginx!` по IP балансировщика.
![alt text](screens/Screenshot_2026-05-11_13-22-30.png)

