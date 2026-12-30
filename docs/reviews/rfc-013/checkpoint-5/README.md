# CP5 · GiftUI Host · как читать проект RFC-013

21 декабря 2026 · [RFC-013](../../../rfcs/rfc-013-external-application-and-backend-integration.md) · `external-application-integration` · стадия decision, RFC в статусе draft. Работа после MVP в контексте ITERATION-004.

**Предлагаемая архитектура.** Продукт выбирает состав и сохраняет контроль над циклом и оборудованием. Общая часть Host связывает проверенный состав с одной сессией. Три координатора отвечают за запуск, возможность исполнить один шаг и остановку. Runtime сохраняет семантику UI, Backend принимает кадр, Input сохраняет происхождение контакта. Для Static эти обязанности можно специализировать без отдельного объекта на каждую роль.

Для первого чтения достаточно [карты контрактов](../../../rfcs/rfc-013-external-application-and-backend-integration.md#session-contracts) и [примера одной сессии](../../../rfcs/rfc-013-external-application-and-backend-integration.md#one-session-from-first-screen-to-stop). Дальше полезно проверить три решения на конкретных переходах.

| Граница | Предложение | Как попытаться его опровергнуть |
| --- | --- | --- |
| [Кадр](../../../rfcs/rfc-013-external-application-and-backend-integration.md#direct-frame-offer) | Вызывать endpoint напрямую внутри разрешённого шага. Факт передачи подтверждает владелец, который видит первый необратимый эффект. | Одинаковая ошибка производителя до и после записи первого тайла. Контрольный случай — ложное принятие без передачи. T13–15. |
| [Возможности](../../../rfcs/rfc-013-external-application-and-backend-integration.md#independent-endpoint-validation) | До активации независимо описать ограничения endpoint. Один раз разрешить вклады сборки, сверить результат, затем проверить тождество созданной привязки. | После пробы открыть устройство заново с тем же описанием. Проверить отказ при превышении бюджета последней допустимой реализации на одну операцию. T03–05. |
| [Ошибка запуска](../../../rfcs/rfc-013-external-application-and-backend-integration.md#failed-start-cleanup-ownership-and-failure-delivery) | После failed доступна только очистка. Возвращать первичную ошибку, когда все зависимые обращения завершены. | При регистрации поставить callback в очередь и вернуть ошибку. Переиспользовать адрес после возврата start и попытаться доставить старый callback. T07–08. |

## Что требуется решить при ревью

**Первым разобрать Q01.** [SPEC-009](../../../specs/spec-009-execution-cycle-and-frame-handoff.md#error-handling) и [SPEC-014](../../../specs/spec-014-backend-integration.md#offer-reservation-and-consumption) дают разные основания для классификации незавершённого тела после передачи. Кандидат для согласования — принимать подтверждённую передачу, сохранять точную причину и обязательную защитную реакцию. Нужен вывод владельцев о свидетельстве передачи и судьбе маршрутизации. Ни таблица recording-пути, ни тест endpoint по отдельности этого не доказывают.

**Затем Q02–04.** Сверить терминальность failed с очисткой, проверить публичную доступность привязок и решить, как выразить независимую проверку endpoint. [Единый реестр вопросов](../../../rfcs/rfc-013-external-application-and-backend-integration.md#open-questions) содержит варианты, владельцев и основания закрытия. Для Q05–07 остаются доказательства поддержки, безопасности конкретного пути и уменьшения цены настройки. Q08 закрыт записью о принятии [Proposal](../../../iterations/iteration-003-review/proposal-007-acceptance.md#revision-acceptance--2026-11-28).

## Указатель по требованиям

[Потребности и требования](../checkpoint-1/requirements.md) → [механизмы](../checkpoint-2/mechanisms.md) → [контракты](../checkpoint-3/contracts.md) → [проверки](../checkpoint-4/stress-tests.md) → [архитектурное предложение](../../../rfcs/rfc-013-external-application-and-backend-integration.md#proposed-design).

Ссылка ведёт к основной части RFC для разбора строки. Полный состав связей с ролями, EI, механизмами, вопросами и случаями проверки есть в [traceability.yaml](traceability.yaml). Для четырёх внешних проверок указано действие вне сессии. T22–24 служат проверками на будущее. Включение требования в RFC не означает, что оно выполнено.

| Требование CP1 | Раздел RFC-013 | Контракты CP3 или внешняя проверка | Случаи CP4 |
| --- | --- | --- | --- |
| REQ-01 · Внешнее приложение | [Публичный вход](../../../rfcs/rfc-013-external-application-and-backend-integration.md#what-each-consumer-can-observe) | C01, C05 | T01 |
| REQ-02 · Цена настройки | [Контроль настройки](../../../rfcs/rfc-013-external-application-and-backend-integration.md#evidence-matrix-and-discriminating-checks) | Сравнение | T20 |
| REQ-03 · Работа без платы | [Раннер без платы](../../../rfcs/rfc-013-external-application-and-backend-integration.md#deterministic-replay-across-bindings) | C05, C13 | T01, T18 |
| REQ-04 · Замена приложения | [Замена клиента](../../../rfcs/rfc-013-external-application-and-backend-integration.md#application-migration-and-substitution) | C01 | T01, T23 |
| REQ-05 · Замена вывода | [Независимый адаптер](../../../rfcs/rfc-013-external-application-and-backend-integration.md#what-the-substitution-check-proves) | C01, C05, C11, C13 | T01, T04, T18 |
| REQ-06 · Плата и компоненты разных поставщиков | [Сборка из пресета](../../../rfcs/rfc-013-external-application-and-backend-integration.md#assemble-once-at-the-application-boundary) | C01, C05, C14 | T02, T19 |
| REQ-07 · Переопределение периферии | [Границы переопределения](../../../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities) | C01, C14 | T02, T19 |
| REQ-08 · Повторное использование драйвера | [Владение данными](../../../rfcs/rfc-013-external-application-and-backend-integration.md#borrowed-streams-are-not-retained-transfer-payloads) | C01, C03, C10 | T02, T06, T15, T19, T23 |
| REQ-09 · Смена транспорта | [Интерфейс транспорта](../../../rfcs/rfc-013-external-application-and-backend-integration.md#common-coordination-and-raster-specific-composition) | C01, C10 | T02, T14 |
| REQ-10 · Допуск конфигурации | [Порядок проверок](../../../rfcs/rfc-013-external-application-and-backend-integration.md#independent-endpoint-validation) | C02, C12 | T03, T05 |
| REQ-11 · Свойства устройства | [Проба и состояние](../../../rfcs/rfc-013-external-application-and-backend-integration.md#independent-endpoint-validation) | C04, C12 | T03, T04, T05 |
| REQ-12 · Заявленные потребности UI | [Варианты нагрузки](../../../rfcs/rfc-013-external-application-and-backend-integration.md#declared-needs-and-setup-outcomes) | C04, C12 | T05 |
| REQ-13 · Пригодность памяти | [Проверка резервов](../../../rfcs/rfc-013-external-application-and-backend-integration.md#memory--binary-size) | C02, C03 | T05, T06, T15 |
| REQ-14 · Стоимость и профиль | [Учёт ресурсов](../../../rfcs/rfc-013-external-application-and-backend-integration.md#memory--binary-size) | C03 | T06, T19, T24 |
| REQ-15 · Ресурсы приложения | [Привязка ресурсов](../../../rfcs/rfc-013-external-application-and-backend-integration.md#replaceable-input-and-application-resource-bindings) | C01, C02, C03 | T05, T06 |
| REQ-16 · Частичный запуск | [Незавершённый старт](../../../rfcs/rfc-013-external-application-and-backend-integration.md#failed-start-cleanup-ownership-and-failure-delivery) | C05, C11, C12 | T07, T08, T17 |
| REQ-17 · Шаг во внешнем цикле | [Один шаг](../../../rfcs/rfc-013-external-application-and-backend-integration.md#opportunity-and-device-progress) | C06, C07, C10 | T09, T10, T11, T16 |
| REQ-18 · Пробуждение без потери фактов | [Пробуждение и срок](../../../rfcs/rfc-013-external-application-and-backend-integration.md#opportunity-and-device-progress) | C06, C07 | T09, T10, T16 |
| REQ-19 · Контакт с показанным экраном | [Происхождение ввода](../../../rfcs/rfc-013-external-application-and-backend-integration.md#replaceable-input-and-application-resource-bindings) | C01, C08 | T04, T12, T22 |
| REQ-20 · Публикация и повтор | [Исходы F-02 и F-06](../../../rfcs/rfc-013-external-application-and-backend-integration.md#failure-case-disposition-for-public-review) | C09, C12 | T08, T13, T14, T17 |
| REQ-21 · Передача ответственности | [Передача кадра](../../../rfcs/rfc-013-external-application-and-backend-integration.md#direct-frame-offer) | C08, C09, C10, C12 | T04, T08, T11, T12, T13, T14, T15, T17, T22 |
| REQ-22 · Диагностика и решение продукта | [Различимые исходы](../../../rfcs/rfc-013-external-application-and-backend-integration.md#failure-case-disposition-for-public-review) | C12 | T07, T08, T13, T14, T17 |
| REQ-23 · Закрытие сессии | [Остановка](../../../rfcs/rfc-013-external-application-and-backend-integration.md#drive-and-retire-a-session) | C11 | T07, T09, T12, T16 |
| REQ-24 · Последний доступ к памяти | [Срок займа](../../../rfcs/rfc-013-external-application-and-backend-integration.md#borrowed-streams-are-not-retained-transfer-payloads) | C02, C03, C10, C11 | T04, T06, T07, T15, T16, T22 |
| REQ-25 · Сохранность общего сервиса | [Общая шина](../../../rfcs/rfc-013-external-application-and-backend-integration.md#drive-and-retire-a-session) | C03, C11 | T02, T06, T07, T16, T22 |
| REQ-26 · Управляемый прогон | [Управление шагами](../../../rfcs/rfc-013-external-application-and-backend-integration.md#deterministic-replay-across-bindings) | C01, C06, C07, C13 | T09, T10, T12, T18, T24 |
| REQ-27 · Сравнение с целью | [Уровни сравнения](../../../rfcs/rfc-013-external-application-and-backend-integration.md#evidence-from-the-december-stress-tests) | C12, C13 | T12, T17, T18, T24 |
| REQ-28 · Инструкции для двух аудиторий | [Проверка руководств](../../../rfcs/rfc-013-external-application-and-backend-integration.md#testing-strategy) | Инструкции | T20 |
| REQ-29 · Воспроизводимая конфигурация | [Фактическая сборка](../../../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities) | C14 | T02, T19, T24 |
| REQ-30 · Границы поддержки | [Область доказательств](../../../rfcs/rfc-013-external-application-and-backend-integration.md#support-claims-and-responsibilities) | C14 | T02, T19 |
| REQ-31 · Самостоятельный выпуск | [Выбор выпуска](../../../rfcs/rfc-013-external-application-and-backend-integration.md#testing-strategy) | Выпуск | T21 |
| REQ-32 · Смена сопровождающего | [Репетиция передачи прав](../../../rfcs/rfc-013-external-application-and-backend-integration.md#requirements) | Преемственность | T21 |

## Границы доказательств и следующий проход

Проверка CP5 охватила структуру RFC по шаблону и соответствие индекса исходным записям CP1–CP4. У всех 32 требований есть хотя бы одна проверка вне будущих сценариев T22–24. Сохранены исходные таблицы EI и F-01–06. В текущей редакции исправлены четыре ссылки на discovery v17. Общий валидатор всё ещё сообщает о 31 [ранее известном расхождении статусов](../answers-and-companion-amendments.md#validation-and-retained-limitation) для принятых ADR, ссылающихся на вновь открытые RFC-002/003/005/006.

[Эксперимент CP4](../checkpoint-4/evidence.md) подтверждает локальные эффекты на уровне адаптера Pi. Из 239 прошедших штатных тестов нельзя вывести пригодность полной сборки. Два опровергнутых предположения дополнительного теста касаются разбиения регионов и частичной записи. Полный путь resolver и физический показ остаются непроверенными.

Для CP6 провести независимую проверку четырёх предложенных [групп решений](../../../rfcs/rfc-013-external-application-and-backend-integration.md#decision-summary). Для каждого возражения указать сценарий, нарушенное обещание, владельца и наблюдение, которое отличит исправление от сохранения текущего поведения. Проверять отдельно архитектурную согласованность и достаточность доказательств для конкретной поставки. Одобрение RFC и принятие ADR остаются за сопровождающим.
