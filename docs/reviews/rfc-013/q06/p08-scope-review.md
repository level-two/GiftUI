# Q06 · Предложение по пересмотру ITERATION-004 и P08

27 декабря 2026 года · Для обсуждения · База `cefbfcf6` · [Q06.1](README.md)

**Предложение не принято.** Действует [ITERATION-004, редакция 13](../../../iterations/iteration-004-backend-and-application-integration.md). Ниже приведён проект изменений для следующей редакции. Он не меняет принятую архитектуру, не назначает срок переноса, не разрешает реализацию и не возобновляет эксперименты.

## Зачем пересматривать

Цель I4 — дать внешнему приложению и автору адаптера воспроизводимый путь к рабочему стеку. Для этого нужно установить, какие данные реально передаются между владельцами и когда ими можно снова пользоваться. Поддержка каждой исторической формы передачи данных как части универсального Host требует отдельного обоснования.

Уже принятое сужение объёма работы существенно. [Заморозка P08](../../../iterations/iteration-003-review/p08-freeze-and-certification-transfer.md) исключила повторную кампанию ради результата PASS. Редакция 12 уже оставила общие исследования вне I4. При этом W0/W4 по-прежнему требуют классификации всех B1–B4 и девяти критериев. W2 требует квалификации Counter перед зависимым внедрением Analyzer. [Редакция 13](../../../iterations/iteration-004-backend-and-application-integration.md#approved-bounded-spec-006-and-dynamic-compatibility-dispositions--2026-11-10) отдельно передала конкретные проверки Dynamic в I4-07.

Цена старого пути наблюдаема. В [FW-038](../../../future-work/fw-038-scoped-contract-validation-cost.md) один прогон macOS Dynamic занял около 130 минут. Это единичное наблюдение. Экономия от предложения не измерена. Есть и причина сохранить строгую проверку реального пути. [ADR-039](../../../adrs/adr-039-scoped-storage-ownership.md#context) фиксирует прежний кадр стека 58 648 байт при лимите 27 648. Удаление проверок не уменьшает расход памяти.

## Нужно ли наследовать конструкцию P08

**Отдельная развилка для обсуждения.** Даже при неизменном порядке допуска можно отказаться от идеи выводить архитектуру Host из устройства тестовой сборки. [Задача P08](../../../iterations/iteration-003-review/rfc-014-implementation-plan.md) проверяла конечную нагрузку, лимиты и работу Runtime на четырёх маршрутах. [ITERATION-003](../../../iterations/iteration-003-dev-ux-improvement.md#application-and-responsibility-boundaries) прямо разрешала внутреннюю тестовую композицию. Для I4 ценен второй независимый потребитель. Один Analyzer может незаметно полагаться на собственную привилегированную настройку.

В [CounterPipelineOwner](../../../../Tests/ContractFixtures/SPEC015/RuntimeDerived/CounterPipelineOwner.swift) уже есть отдельные исполнители и разграничение доступа к полям. Однако один путь объединяет модель и codec Counter, Geometry, Interaction, доступ через CounterControl к endpoint и наблюдения за Backend. Перенос всего агрегата в библиотеку сохранит эти зависимости.

### Что показали старые сборки nRF

| Наблюдение | Граница вывода |
| --- | --- |
| [Создание на 63e717d1](../../../../Tests/ContractFixtures/SPEC015/Evidence/rfc-014-p08/remaining-implementation/r07-firmware-recipe/production-attempt/backing-realization/phase-split/result.md) требовало 58 648 байт в одном кадре стека при лимите 27 648. | Даже без внешних вызывающих функций конкретный конструктор не помещался. Проблема переноса больших значений заслуживает проверки в новой сборке. |
| В [промежуточной раскладке типов](../../../implementation-designs/spec-015-p08-physical-representation-assessment.md#actual-cause) из 3 532 байт Pipeline на endpoint приходилось 1 868, включая 1 148 для записи вывода. Четыре полных ключа занимали ещё 824. | Размер типа не определяет пик стека. В последующем коде endpoint и ключи вынесены в CounterControl. Полные ключи сохраняют самостоятельное назначение. |
| [Тестовое хранилище](../../../../Tests/ContractFixtures/SPEC015/RuntimeDerived/StaticCounterEmbeddedBacking.swift) резервирует 4 × 34 720 байт. В [плане сценариев](../../../../Tests/ContractFixtures/SPEC015/RuntimeDerived/CounterScopedStorage.swift) обычный Host занимает один слот, часть другого используется для метаданных. Для одного из обменов нужны два активных слота и отдельная память для метаданных. | [Четыре одновременно действующих профиля не требуются](../../../implementation-designs/spec-015-p08-fixture-metadata-scratch.md). Один слот также не доказан как достаточный для реальной сессии. |
| В [ELF e649c5d2](../../../../Tests/ContractFixtures/SPEC015/Evidence/rfc-014-p08/scoped-storage/p08-current-firmware-live-ram-result.md) после возврата конструктора два тестовых вызова counterHostCorpus и counterWakeControls удерживали вместе 16 944 из 56 888 байт установленной нижней границы стека. | Расчёт верен для этого образа. Вычитание тестовых функций не даёт прогноза для другого образа. Позднее [проверили размещение другой сборки](../../../../Tests/ContractFixtures/SPEC015/Evidence/rfc-014-p08/scoped-storage/p08-current-firmware-final-fit-independent-review.md) с отдельным бюджетом ADR-040. |

Это разные срезы истории. Их числа нельзя суммировать. Они обосновывают раздельную проверку тестовой и поставляемой композиций. Необходимость единой схемы заимствований для любого Host из них не следует. [RFC-015, B3](../../../rfcs/rfc-015-p08-scoped-storage-ownership.md) сохраняет этот вопрос даже для исходного P08.

### Альтернативы для I4

1. **Извлечь существующий координатор.** Проще сопоставлять код и прежние проверки. Есть риск перенести в публичную архитектуру зависимости Counter и специальную цепочку владения endpoint.
2. **Спроектировать внешний Counter от контрактов участников.** Сохранить нагрузку, ожидаемые результаты и негативные случаи P08. Переиспользовать проверенные реализации по отдельности. Начать с обычного приложения, затем заменить только дисплей на recording adapter в той же сборочной схеме. Внедрение отказов и полный набор тестовых сценариев оставить в тестах. Для каждого поставляемого пути учитывать всю реально включённую инфраструктуру. Результаты записывающего адаптера не доказывают работу физического транспорта.
3. **Оставить только Analyzer.** Экономит отдельную интеграцию ценой потери независимой проверки внешнего приложения и переносимости настройки. Потребуется пересмотреть цель PROPOSAL-007 и I4-AC-001–005/013.

Предпочтителен второй вариант. Редакция 13 уже требует отделить тесты и установить назначение прежнего кода. Уточнение касается исходной точки проектирования. Для каждой старой обязанности допускается новая реализация с проверкой эквивалентности. Удаление прежнего покрытия до такой проверки исключено. Само по себе это не требует изменения порядка Counter → Analyzer.

**Проверка на примере S2.** При прямой передаче кадра от Frontend/Runtime к Backend можно исключить прежнюю цепочку через Control.backend.write, если её действительно нет ни в одном из адаптеров. Backend отвечает за срок жизни своего endpoint, Frontend сохраняет состояние между кадрами. При отказе нельзя опубликовать отвергнутый результат. Заём прекращается до возврата, если выбран синхронный контракт. При остановке исключён поздний доступ к возвращённой памяти. Для реально используемых C-вызовов и вложенных обработчиков Stroke остаются проверки S1/S3. Применяется [порядок замены и независимой проверки](../../../iterations/iteration-003-review/p08-unmet-safety-closeout-disposition.md#restricted-reuse-register).

**Выбор способа хранения отложить до конкретной потребности.** Сначала проверить, достаточно ли собственных хранилищ участников. Для крупных данных Static рассмотреть стабильное размещение у владельца с кратким исключительным доступом на операцию. Состояние принятого кадра и маршрутизация ввода переживают такой доступ. [Хранилище Analyzer](../../../../Sources/SignalAnalyzerTargetHost/StaticSignalAnalyzerNRFRuntimeStorage.swift) иллюстрирует выдачу доступа к стабильным владельцам на время композиции. Применимость более коротких займов остаётся гипотезой. Если заём действительно должен жить всю сессию, сравнить с механизмом RFC-015 только на этой границе. Изменение предписанного контракта требует отдельного решения до реализации.

После разрешения реализации сравнить создание, обслуживание и остановку при одинаковых инструментальной цепочке, профиле, нагрузке и условиях вывода. Сначала установить стоимость обычной сборки. Отдельно менять адаптер или добавлять тестовый код, по одному фактору за раз. Сверить поведение, стек, размещение, аллокации и последний доступ к памяти. Если предел нарушен уже в обычной сборке, локализовать причину до выбора более сложной модели хранения. Старую кампанию P08 для этого возобновлять не требуется.

## Варианты изменения объёма и порядка

| Вариант | Что меняется | Цена |
| --- | --- | --- |
| A · Оставить редакцию 13 | Использовать уже разрешённое повторное применение доказательств, сохранить полный разбор матрицы и последовательность Counter → Analyzer. | Минимальный риск пропуска зависимостей. Сохраняется работа по историческим вариантам и ожидание Counter. |
| B · Проверять выбранные пути | Сначала установить фактические зависимости каждой из трёх сборок. Полный разбор невостребованных вариантов отложить. Сохранить проверки используемых механизмов. Отдельно решить вопрос последовательности. | Нужна проверяемая граница применимости. Пропущенная общая зависимость может сделать вывод ошибочным. |
| C · Ограничить I4 демонстрацией | Отложить квалификацию продукционного пути вместе с соответствующим внедрением. Потребуется заново согласовать цель I4, I4-AC-001–005/008/012/013 и перенос результатов Analyzer. | Демонстрация не подтверждает поставку поддерживаемого Host, совместимость и пригодность на целевом устройстве. |

**Рекомендация — B с двумя независимыми решениями.** Первое сокращает обязательный разбор старой инфраструктуры. Второе меняет порядок допуска. Их можно рассматривать по отдельности.

### Объём

- Отправная точка — реальные точки входа внешнего Counter, заменяемого recording adapter и Analyzer. Проследить выбранные вызовы, физическое хранилище, мосты, callback и освобождение, включая ошибки и условные ветви профилей. Для общих участков использовать одну проверку, если применимость к каждой сборке обоснована.
- Заменить обязательный полный обход старой матрицы в W0/W4 на проверку достижимых зависимостей. Допускать групповое исключение целиком отсутствующей реализации по данным о составе, путях вызова и линковке. Учитывать косвенные вызовы и зависимости времени компиляции. Неясная применимость остаётся блокирующей для зависимого пути.
- Невостребованные варианты остаются непроверенными. Сохранить ссылку на исходные критерии и основания исключения. Возвращаться при подключении потребителя, смене механизма или запросе полного соответствия. Не создавать общий реестр или обязательный новый инструмент.
- Сохранить обязательства редакции 13 по DynamicRuntimeProfileBinding и фактическим фабрикам Analyzer. Перенос инфраструктуры старого теста сам по себе их не выполняет.

### Порядок

Сохранить Counter первым внешним потребителем. Разрешить внедрение Analyzer до завершения исключительно специфичных для Counter проверок только после независимого подтверждения общих зависимостей, их применимости к Analyzer и собственных критериев Analyzer. Сейчас редакция 13 уже разрешает раннюю подготовку проекта Analyzer. Предлагаемое изменение касается именно допуска к внедрению. Полный I4-AC-013 остаётся условием принятия Counter и завершения I4. Если независимость нельзя показать, сохраняем прежний порядок.

| Контрпример | Что блокируется по предложению |
| --- | --- |
| Не доказано время жизни общего callback в Backend | Все использующие его пути, включая Analyzer. Доверие поставщику не устраняет известный пробел. |
| Не закрыт расход стека в сборке только Counter с отдельным владельцем памяти | Принятие этой сборки и завершение I4. Для Analyzer нужны свои измерения и доказательство независимости. |
| Старый carrier полностью заменён | Проверяем замену от владельца до последнего доступа. Доказывать прежние адреса выведенного из употребления пути не требуется уже по действующему решению. |
| Реальный транспорт заменён записывающим адаптером | Проверка семантики применима в своей области. Результат не доказывает физический вывод и момент завершения DMA. |

## Что пересмотреть в связанных контрактах

[Распределение RFC-015](../../../iterations/iteration-003-review/rfc-015-delivery-allocation.md) и [принятые поправки к Specs](../../../iterations/iteration-003-review/rfc-015-spec-amendments.md) отделяют конкретные механизмы P08 от семантики. Предлагаемый принцип для будущих поправок — привязывать проверки конкретного носителя данных к использованию этого носителя. При замене нужен проверяемый эквивалент для каждого потребителя. До согласования действуют исходные требования.

| Владелец | Предлагаемая граница | Что сохраняется |
| --- | --- | --- |
| [RFC-015](../../../rfcs/rfc-015-p08-scoped-storage-ownership.md), [ADR-039](../../../adrs/adr-039-scoped-storage-ownership.md) | Сохранить область действия решения для конечной P08-композиции. Не распространять точную цепочку scoped storage на каждый внешний Host. Если замена затрагивает уже предписанную цепочку, сначала рассмотреть конкретную альтернативу в RFC и решении владельца ADR. | Стабильность памяти, исключительный доступ, независимость полномочий, однократное освобождение и сохранность транзакции. |
| [SPEC-011](../../../specs/spec-011-interaction.md) · IN-SO-001–003 | Отделить общие объявления и реальные фабрики от вариантов старых тестовых клиентов. Отложить полную матрицу неиспользуемых форм только после доказательства независимости. | Собственные ключи, парный обмен, commit/refusal, запрет escape и проверка фактических owned-возвратов Analyzer. |
| [SPEC-013](../../../specs/spec-013-runtime-profiles.md) · RP-SO-001–003 | При альтернативном хранении проверять его фактическую инициализацию и достижимые операции. Не требовать реконструкции отсутствующих Optional-переходов старой реализации. | Инвентаризация реальной памяти, отказ на каждом этапе, последняя ссылка, повторная сессия, четыре конфигурации, zero-heap Static, ABI, стек/IRQ, RAM и flash. |
| [SPEC-015](../../../specs/spec-015-host-configuration.md) · HC-SO-001–003 | Отделить критерии полного соответствия исторической матрице от приёмки конкретной поддерживаемой сборки. Положительные и отрицательные проверки связать с фактическим интерфейсом. | Невозможность выхода займа за срок жизни, проверка до активации, первый отказ, очистка, независимые проверки поведения и итоговое ревью. |

Для используемого механизма весь применимый контракт сохраняется. Сокращение отчётности I4 не меняет критерии полного соответствия Spec. Если альтернативный механизм противоречит принятому контракту, зависимая работа ждёт отдельного решения. Для S1–S3 сохраняется [запрет повторного использования](../../../iterations/iteration-003-review/p08-unmet-safety-closeout-disposition.md#restricted-reuse-register) до устранения или замены, проверки и независимого ревью. Исключение [ADR-040](../../../adrs/adr-040-counter-physical-sram-budget.md) не переносится на новый Host. Гарантии RFC-014, ADR-038, требования к совместимости и I4-AC-012 остаются в силе.

## Когда пересмотр оправдан

При чтении исходников на базе `cefbfcf6` получились два разных результата.

- **Порядок.** [Контракт памяти Counter](../../../adrs/adr-040-counter-physical-sram-budget.md) ограничен одной композицией. Проверка конкретной компоновки SRAM этого образа не подтверждает размещение Analyzer. Это пример независимого результата. Проверки общих функций и их стека всё равно нужны в контексте каждого конечного образа.
- **Объём.** [Драйвер проверок](../../../../scripts/contracts/check-spec-015-counter.py) включает `so06-owned-return` с [CounterPipelineOwner](../../../../Tests/ContractFixtures/SPEC015/RuntimeDerived/CounterPipelineOwner.swift). Хотя имя принадлежит тестовой сборке, проверка различает возврат собственной памяти и выход займа за допустимые границы. Исключить эту группу только по расположению в Tests нельзя. При замене интерфейса нужен эквивалентный отрицательный пример для реального потребителя.

Пока нет подтверждённого семейства, которое удастся исключить именно благодаря поправке. Если все дорогие проверки обусловлены общим кодом, вариант B почти ничего не сэкономит. Тогда разумнее сохранить редакцию 13 и сократить повторные сборки по [FW-038](../../../future-work/fw-038-scoped-contract-validation-cost.md). Если цель — вообще отказаться от квалификации Counter в I4, это уже вариант C.

При выборе B потребуется синхронизировать [RFC-013](../../../rfcs/rfc-013-external-application-and-backend-integration.md#performance), порядок переноса доказательств, [FW-046](../../../future-work/fw-046-non-integration-scoped-storage-residuals.md) и планы владельцев. Подтверждённое совместное использование закрывает только проверенное свойство. Успешный прогон Counter не заменяет проверку Analyzer. Исторический результат P08 не пересматривается.

## Проект изменения объёма

Ниже — предлагаемые поправки к тексту редакции 13 на английском языке. Обе части показаны вместе. Изменения статуса, номера редакции, истории согласования и реестра намеренно отсутствуют. Это материал для [рассмотрения изменения объёма](../../../engineering/ITERATION_SCOPES.md#status-and-scope-changes). Переход к другой реализации не согласован.

```diff
--- a/docs/iterations/iteration-004-backend-and-application-integration.md
+++ b/docs/iterations/iteration-004-backend-and-application-integration.md
@@ -148,0 +149,18 @@
+## Integration dependency scope and order
+
+1. Scope. Review all dependencies of the selected compositions, including
+   shared declarations, conditional builds, callbacks and indirect calls.
+   Group unused variants only with reviewable evidence of exclusion, a link
+   to the original criteria and a trigger for reopening under FW-046.
+   Preserve frozen findings and all evidence required for selected paths.
+   Uncertain dependencies block adoption by affected consumers.
+2. Order. Keep Counter as the first external consumer. Gate Analyzer
+   adoption on its own and shared dependencies. Allow only independently
+   demonstrated Counter-exclusive work to follow Analyzer adoption. If
+   separation is uncertain, retain the original sequence. I4-AC-013 remains
+   mandatory for Counter adoption and I4 closure.
+
+Preserve all other revision 13 requirements including the S1–S3 register,
+the four-configuration matrix and I4-AC-012. Any change to an approved
+technical contract requires its own prior approval.
+
@@ -151 +169 @@
-Revision 12 organizes eight retained items around external integration. P0 means
+The scope organizes eight retained items around external integration. P0 means
@@ -158 +176 @@
-| **W0 — Baseline and handoff** | I4-04 source/evidence handoff and I4-07 dependency classification: P0; I4-05 baseline compatibility review: P1, P0 only for a named tooling blocker | Pin approved Swift 6.4/SDK/source/artifacts; classify reuse/refresh/unmet and required/deferred RFC-015 residuals. Record I4-AC-006. Preserve human iteration-3 handoff and revision-11 affected-reuse gates. |
+| **W0 — Baseline and handoff** | I4-04 source/evidence handoff and I4-07 dependency classification: P0; I4-05 baseline compatibility review: P1, P0 only for a named tooling blocker | Pin approved Swift 6.4/SDK/source/artifacts; classify selected dependencies and justify grouped exclusions. Record I4-AC-006. Preserve human iteration-3 handoff and revision-11 affected-reuse gates. |
@@ -160,2 +178,2 @@
-| **W2 — External counter** | I4-01 packages, I4-02 reusable backend/recording adapter, counter I4-03: P1; applicable I4-07 storage dependencies and I4-04 counter certification: P0 | Qualify supported/recording compositions on all four configurations, including I4-AC-013 before dependent analyzer adoption; map responsibilities and evidence reuse. |
-| **W3 — Analyzer adoption** | Analyzer I4-03 migration: P1; I4-07 actual dispatcher/ownership residuals and I4-04 resource/workload certification: P0 | Use the qualified reusable host and existing approved observation contracts. Complete analyzer P09–P12, applicable I4-AC-001–004/008 and I4-AC-012 before production cutover. No RFC-016 migration dependency. |
+| **W2 — External counter** | I4-01 packages, I4-02 reusable backend/recording adapter, counter I4-03: P1; applicable I4-07 storage dependencies and I4-04 counter certification: P0 | Qualify supported/recording compositions on all four configurations, with I4-AC-013 before Counter adoption. Map shared dependencies before Analyzer adoption. |
+| **W3 — Analyzer adoption** | Analyzer I4-03 migration: P1; I4-07 actual dispatcher/ownership residuals and I4-04 resource/workload certification: P0 | Require independently verified shared and Analyzer paths and existing approved observation contracts. Complete analyzer P09–P12, applicable I4-AC-001–004/008 and I4-AC-012 before production cutover. No RFC-016 migration dependency. |
@@ -190 +208 @@
-| I4-07 — Integration-required RFC-015 residuals | RFC-015, ADR-039, SPEC-011/013/015; revision 12 | Classify every B1–B4 / ownership-criterion residual; complete all shared, counter, adapter and analyzer dependencies, including actual owned dispatcher factories and certification | Approved owner plans; retain full-contract unmet dispositions for excluded residuals in FW-046; no weakening of applicable contracts |
+| I4-07 — Integration-required RFC-015 residuals | RFC-015, ADR-039, SPEC-011/013/015; revision 12 | Classify selected dependencies against B1–B4 and the ownership criteria. Complete all shared, counter, adapter and analyzer obligations, including actual owned dispatcher factories and certification | Approved owner plans; retain full-contract unmet dispositions for excluded residuals in FW-046; no weakening of applicable contracts |
@@ -230 +248 @@
-compositions, and activation/refusal/teardown before dependent analyzer adoption.
+compositions, and activation/refusal/teardown before Counter adoption.
@@ -251,2 +269,2 @@
-completion prerequisite. S1–S3 affected-reuse restrictions remain binding; transferred
-certification must pass on the supported counter host before dependent adoption.
+completion prerequisite. S1–S3 affected-reuse restrictions remain binding. Qualify shared
+dependencies before use by either application.
@@ -300,3 +318,3 @@
-   For I4-07, reconcile the P08 residual matrix against every RFC-015 B1–B4
-   obligation and all nine adopted ownership criteria. Classify each residual by
-   concrete integration dependency; retain excluded residuals under FW-046.
+   For I4-07, map each dependency to applicable RFC-015 B1–B4 obligations
+   and ownership criteria. Preserve exclusions under FW-046 with the
+   supporting evidence for each excluded family.
@@ -309 +327 @@
-   on all four routes, and record evidence reuse/refresh before analyzer adoption.
+   on all four routes. Record and qualify shared dependencies before Analyzer adoption.
@@ -456 +474 @@
-| I4-AC-008 | Every RFC-015 B1–B4 and nine adopted ownership criteria has a residual/applicability disposition; all dependencies of selected shared/counter/adapter/analyzer paths are implemented and evidenced; excluded residuals remain explicitly unmet under FW-046 | All four governed configurations; applicable target evidence unchanged | Exact caller/physical inventory and P08 reuse/refresh ledger, approved owner plans and independent conformance review; mandatory actual analyzer factory positives/negatives retained. Dependency evidence required for exclusion; no full RFC/Spec completion inferred |
+| I4-AC-008 | Selected dependencies have a criterion-level RFC-015 disposition and excluded families have independent scope review. All dependencies of selected shared/counter/adapter/analyzer paths are implemented and evidenced; excluded residuals remain explicitly unmet under FW-046 | All four governed configurations; applicable target evidence unchanged | Exact caller/physical inventory and P08 reuse/refresh ledger, approved owner plans and independent conformance review; mandatory actual analyzer factory positives/negatives retained. Dependency evidence required for exclusion; no full RFC/Spec completion inferred |
@@ -461 +479 @@
-| I4-AC-013 (counter portions of IT-AC-007/008) | Frozen P08 composition-specific residuals are mapped to retained/replacement evidence; supported reusable counter host has complete required safety, cold/allocation, stack/IRQ, ABI and resource certification before adoption and dependent analyzer adoption | All four governed configurations; applicable provider/target evidence and supported/recording compositions | [Freeze allocation and classification](iteration-003-review/p08-freeze-and-certification-transfer.md); exact input/artifact and reuse/refresh/unmet ledger, early target feasibility, independent final conformance review, unchanged budgets; no implied historical P08 PASS |
+| I4-AC-013 (counter portions of IT-AC-007/008) | Frozen P08 composition-specific residuals are mapped to retained/replacement evidence; supported reusable counter host has complete required safety, cold/allocation, stack/IRQ, ABI and resource certification before Counter adoption and I4 closure. Analyzer requires shared and Analyzer evidence before adoption | All four governed configurations; applicable provider/target evidence and supported/recording compositions | [Freeze allocation and classification](iteration-003-review/p08-freeze-and-certification-transfer.md); exact input/artifact and reuse/refresh/unmet ledger, early target feasibility, independent final conformance review, unchanged budgets; no implied historical P08 PASS |
@@ -484 +502 @@
-  [2026-10-13 acceptance](iteration-003-review/rfc-015-contract-acceptance.md). I4-07 owns integration-required RFC delivery and complete residual classification;
+  [2026-10-13 acceptance](iteration-003-review/rfc-015-contract-acceptance.md). I4-07 owns integration-required RFC delivery and selected-path classification with reviewed exclusions.
@@ -533,2 +551,2 @@
-design still follows RFC-013 and owner contract gates. Revision 12 governs integration scope;
-applicable P08 safety and proof obligations remain in force.
+design still follows RFC-013 and owner contract gates. The selected dependencies govern integration scope.
+Applicable P08 safety and proof obligations remain in force.
@@ -551 +569 @@
-must record exact exclusions, evidence and revisit triggers; required dependencies
+must record scoped exclusions, evidence and revisit triggers. Required dependencies
```
