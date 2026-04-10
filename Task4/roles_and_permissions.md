# Ролевая модель доступа к Kubernetes — PropDevelopment

## Организационная структура и группы пользователей

Компания PropDevelopment включает следующие подразделения, которым необходим доступ к Kubernetes-кластеру:

| Подразделение / роль в компании | Группа K8s (O= в сертификате) | Примеры сотрудников | Уровень доступа |
|---|---|---|---|
| **Менеджеры, аналитики, бухгалтеры** | `propdev-managers` | Менеджеры по продажам, менеджеры по работе с собственниками, бизнес-аналитики, бухгалтеры | Только просмотр (read-only) |
| **Разработчики и DevOps-инженеры** | `propdev-developers` | Backend-разработчики, DevOps-инженеры, QA-инженеры | Управление ресурсами кластера (без доступа к секретам) |
| **Специалисты по информационной безопасности** | `propdev-infosec` | Специалист по ИБ, администраторы Active Directory | Полный просмотр + доступ к секретам (привилегированные действия) |

## Роли и полномочия

| Роль (ClusterRole) | Права роли | Группы пользователей | Обоснование |
|---|---|---|---|
| `propdev-viewer` | **Только чтение** (get, list, watch) для: pods, pods/log, services, endpoints, configmaps, events, namespaces, deployments, replicasets, statefulsets, daemonsets, jobs, cronjobs, ingresses, networkpolicies | **Менеджеры, аналитики, бухгалтеры** (`propdev-managers`) | Менеджеры и аналитики должны иметь возможность просматривать состояние сервисов (например, витрину продаж, CRM, tenant-core-app) для мониторинга и отчётности. Доступ только на чтение исключает случайные изменения. Бухгалтеры могут просматривать состояние accountant-service-1. |
| `propdev-operator` | **Полное управление** (get, list, watch, create, update, patch, delete) для: pods, pods/log, services, endpoints, configmaps, events, deployments, replicasets, statefulsets, daemonsets, jobs, cronjobs, ingresses, networkpolicies, serviceaccounts | **Разработчики и DevOps** (`propdev-developers`) | Разработчики и DevOps-инженеры развёртывают и обновляют 19+ контейнеров системы PropDevelopment. Им необходимо полное управление ресурсами для деплоя, масштабирования и отладки приложений. Доступ к секретам **не предоставляется** — управление секретами выделено в отдельную привилегированную роль. |
| `propdev-secret-reader` | **Только чтение** (get, list, watch) для: secrets | **Специалисты по ИБ** (`propdev-infosec`) | Специалист по информационной безопасности должен иметь возможность просматривать секреты для аудита: проверять, что ключи шифрования (AES-256, RSA 2048+), токены аутентификации, пароли БД и сертификаты TLS хранятся корректно. Это критически важно с учётом того, что в PropDevelopment работает только один специалист по ИБ — ему необходим полный обзор. |

## Связь ролей с группами (Bindings)

| RoleBinding | Namespace | Группа K8s | Роль (ClusterRole) | Результат |
|---|---|---|---|---|
| `propdev-managers-view` | `propdevelopment` | `propdev-managers` | `propdev-viewer` | Менеджеры и аналитики могут просматривать все ресурсы в namespace `propdevelopment` |
| `propdev-developers-operate` | `propdevelopment` | `propdev-developers` | `propdev-operator` | Разработчики и DevOps могут создавать, изменять и удалять ресурсы в namespace `propdevelopment` |
| `propdev-infosec-view` | `propdevelopment` | `propdev-infosec` | `propdev-viewer` | Специалисты по ИБ могут просматривать все ресурсы |
| `propdev-infosec-secrets` | `propdevelopment` | `propdev-infosec` | `propdev-secret-reader` | Специалисты по ИБ могут просматривать секреты для аудита |

## Принципы

1. **Принцип минимальных привилегий (Least Privilege):** каждая группа получает только те права, которые необходимы для выполнения рабочих обязанностей.
2. **Разделение обязанностей (Separation of Duties):** доступ к секретам отделён от управления ресурсами кластера — разработчики не могут читать секреты, а специалисты по ИБ не могут изменять деплойменты.
3. **Привязка к организационной структуре:** группы K8s соответствуют реальным подразделениям PropDevelopment, что упрощает управление доступом при найме/увольнении сотрудников через Active Directory.
4. **Namespace-scoped доступ:** все привязки ролей действуют только в namespace `propdevelopment`, что обеспечивает изоляцию от системных компонентов кластера.
