# Task4 — RBAC для Kubernetes

## Ролевая модель

| Роль | Права роли | Группы пользователей |
|---|---|---|
| namespace-viewer | Просмотр ресурсов в рамках своего namespace: pods, deployments, services, configmaps, ingresses, events, jobs, cronjobs, replicasets, persistentvolumeclaims. Без доступа к secrets, roles и rolebindings. | sales-viewers, tenant-viewers, finance-viewers, data-viewers |
| namespace-operator | Управление ресурсами приложений в рамках своего namespace: create/get/list/watch/update/patch/delete для deployments, statefulsets, daemonsets, services, ingresses, configmaps, jobs, cronjobs, persistentvolumeclaims, horizontalpodautoscalers. Просмотр pod logs. Без доступа к secrets и RBAC-объектам. | sales-operators, tenant-operators, finance-operators, data-operators |
| secret-reader | Просмотр secrets в конкретном namespace: get/list/watch secrets. Используется только для ограниченного круга доверенных пользователей. | security-auditors, incident-response |
| platform-admin | Полный административный доступ к кластеру: namespaces, nodes, RBAC, secrets, workloads, storage, network policies и другие кластерные ресурсы. | platform-admins, sre, devops-leads |

## Соответствие ролей организационной структуре

- sales-viewers / sales-operators → домен продаж, namespace `sales`
- tenant-viewers / tenant-operators → домен собственников и smart home, namespace `tenant`
- finance-viewers / finance-operators → финансовый домен, namespace `finance`
- data-viewers / data-operators → дата-платформа, namespace `data`
- security-auditors / incident-response → привилегированный доступ к secrets только в согласованных namespace
- platform-admins / sre / devops-leads → полный административный доступ к кластеру

---

## Обоснование выбранной модели

Ролевая модель построена по принципу минимально необходимых привилегий и учитывает организационную структуру компании.  
Доступ к ресурсам Kubernetes разделён по доменным namespace: `sales`, `tenant`, `finance`, `data`, `platform`.

Основные принципы модели:
- пользователи бизнес-доменов получают доступ только к ресурсам своего namespace;
- права на просмотр отделены от прав на изменение;
- доступ к secrets вынесен в отдельную привилегированную роль и не входит в стандартные роли просмотра и эксплуатации;
- полный доступ к кластеру имеют только администраторы платформы;
- домены `tenant` и `finance` рассматриваются как наиболее чувствительные, поскольку работают с персональными и финансовыми данными.

Такой подход соответствует выводам из предыдущих заданий:
- у компании есть проблемы с разграничением доступа;
- в tenant-, finance- и smart-home-контуре обрабатываются чувствительные данные;
- внешние интеграции и критичные данные должны быть изолированы и доступны только ограниченному кругу пользователей.