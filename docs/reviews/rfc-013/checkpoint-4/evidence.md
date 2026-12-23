# CP4 · наблюдения и воспроизведение

[Стресс-тесты](stress-tests.md) · [Передача кадра](frame-handoff.md) · [Индекс](traceability.yaml)

**База** `iteration-004-host` · `4dd6987695e0be1335978f156fa8ccdb587621b0`. Swift 6.4, arm64-apple-macosx, локальная отладочная сборка с флагами Dynamic и инструментированием capabilities. Два запуска с отдельной контрольной сборкой дали одинаковые результаты. Рабочие Sources, Tests и Package.swift не менялись.

| Наблюдение | Результат | Ограничение |
| --- | --- | --- |
| Выбранные штатные тесты | 239 прошли, 0 ошибок | Четыре тестовые цели Execution, BackendIntegration, DisplayCore, PlatformRaspberryPi и два файла HostConfigurationTests. Полная сборка приложения и общий тестовый барьер не пройдены. |
| Передача после необратимого эффекта | `everyPosttransferBodyResultIsAcceptedAndMechanicallyFinished` прошёл по пяти значениям | Передача смоделирована флагом sink. Полный путь нормализации, устройство и физический показ не проверялись. |
| Очередь, wake и ввод | В том числе прошли `workArrivingAfterSealIsDeferredAndRequestsFreshWake`, `frameBoundaryAndFactDeadlineAreExactAndInclusive`, `pointerProvenanceAndSequenceFailureCancelWithoutQueuing` | Локальные правила. Доставка платформой, время физического наблюдения и изоляция при перезапуске требуют отдельных проверок. |
| Дополнительный тест `cp4Projection` | Один тест, две опровергнутые гипотезы. Обе проверки воспроизведены после повторной сборки. | Реальные типы writer, target и projection. Вместо mmap используется байтовый массив. Доступ package внутри тестового пакета. Внешняя сборка EI-002 не доказана. |

## Что произошло на PiScreen

Верхняя строка, 240 × 240 в 480 × 320, область изображения начинается с x=80. Первые три физических пикселя по смещению 160 байт. A — красный RGB565 `F800`, B — зелёный `07E0`, 0 — исходный ноль.

| Логическая запись в первом payload | Результат submitPayload | Три пикселя в памяти |
| --- | --- | --- |
| x=0, длина 2 | completed | A A B |
| x=0 и x=1, по одному | completed | A B B |
| x=0 и **некорректный** x=240, по одному | failureBeforeAcceptance(transportUnavailable) | A A 0 |

**T18.** В [PiScreenGeometry](../../../../Sources/GiftUIPlatformRaspberryPi/PiScreenGeometry.swift) границы округляются наружу. При масштабе 4/3 два диапазона [0,2) и [1,3) перекрываются. В [проекции](../../../../Sources/GiftUIPlatformRaspberryPi/PiScreenFramebufferProjection.swift) выбор исходного пикселя начинается заново для каждого региона. Повторная запись заменяет средний пиксель. Наблюдение опровергает независимость от разбиения. Для признания дефектом требуется определить допустимое разбиение и правило выборки для этой цели.

**T14.** [Writer](../../../../Sources/GiftUIPlatformRaspberryPi/PiScreenDisplayTarget.swift) принял обе записи и завершился. Проекция проверяет регионы последовательно, успевает изменить память и отклоняет второй. В первом payload признак ранее принятой ответственности ещё ложен. Для испытания намеренно создан выход за границу. Это воспроизведение на уровне адаптера. Не установлено, что штатный растеризатор формирует такой пакет, что экран действительно показал префикс или что произошёл повтор кадра. Следующий контроль — пройти тот же путь от валидного потока операций с инъекцией отказа транспорта после префикса.

## Где искать остальные риски

Ниже — чтение исходников, без заявления о воспроизведённой аварии.

| Случай | Подтверждённая деталь | Недостающее доказательство |
| --- | --- | --- |
| T01, T06 | [Проверка действий](../../../../Sources/GiftUIHostConfiguration/HostApplicationStartupValidation.swift) различает профили приложений. [ScopedHostProbe](../../../../Tests/ContractFixtures/SPEC015/RuntimeDerived/ScopedHostProbe.swift) показывает разные способы предоставления хранения. | Две независимые внешние сборки без тестового доступа. Измерить полный срок жизни владельца. |
| T04 | [Pi](../../../../Sources/SignalAnalyzerTargetHost/DynamicSignalAnalyzerPiAssembly.swift) и [nRF](../../../../Sources/SignalAnalyzerTargetHost/StaticSignalAnalyzerNRFAssembly.swift) заявляют `endpointAndDisplayShareHealthOwner: true`. | Проверить, что созданные объекты обращаются к одному живому источнику. Равенство значений не обнаруживает подмену. |
| T07, T08 | [Первый кадр Pi](../../../../Sources/SignalAnalyzerTargetHost/DynamicSignalAnalyzerPiInitialPresentationOwner.swift) различает ошибку конвейера, предложения и здоровья. В [acceptFirstPresentationAndEnableInput](../../../../Sources/SignalAnalyzerTargetHost/DynamicSignalAnalyzerPiLifecycleOwner.swift) все результаты кроме `.presented` уходят в `.endpoint(.invariantViolation)`. | Сравнить факты, полученные внешним клиентом после полной очистки. Установить, где сохраняется конкретная причина. |
| T09 | [begin](../../../../Sources/GiftUIHostConfiguration/HostScheduledOpportunityController.swift) проверяет фазу и равенство отчёта. В [CounterHostOwner](../../../../Tests/ContractFixtures/SPEC015/RuntimeDerived/CounterHostOwner.swift) есть дополнительная проверка привязки. | Проверить защиту в вызывающем коде каждой сборки, включая новую сессию по прежнему адресу. |
| T10, T11 | [Execution](../../../../Sources/GiftUIExecution/ExecutionWakeAccumulator.swift) объединяет причины. У [DisplayTarget](../../../../Sources/GiftUIDisplayCore/DisplayContracts.swift) есть наблюдение здоровья. | Проследить от регистрации причины до реального выхода из сна. Наличие запроса состояния не гарантирует следующего опроса. |
| T12 | [poll](../../../../Sources/GiftUIPlatformRaspberryPi/LinuxPiScreenDevices.swift) передаёт декодеру тип, код и значение. [admit](../../../../Sources/SignalAnalyzerTargetHost/DynamicSignalAnalyzerPiLifecycleOwner.swift) использует `currentPresentationRevision` для пакета контактов. [Аллокаторы](../../../../Sources/GiftUIExecution/IdentityAllocators.swift) локальны для экземпляра. | Проверить границу наблюдения на цели, очистку внешней очереди и различение поколений. Старая пара не должна активировать новый экран. Физическое ложное нажатие не воспроизводилось. |

## Что не удалось измерить

При попытке собрать полный набор для фильтра Pi компилятор остановился в [SignalAnalyzerView](../../../../Sources/SignalAnalyzerPresentation/SignalAnalyzerView.swift) на выводе параметра Schema для State и соответствии View. В отдельной сокращённой сборке встретились расхождения числа параметров DynamicCanvasCallableStorage и вызова `preset.validatedStorageAudit()` в [Pi assembly](../../../../Sources/SignalAnalyzerTargetHost/DynamicSignalAnalyzerPiAssembly.swift) с [объявлением, требующим storage](../../../../Sources/GiftUIHostConfiguration/Generated/SignalAnalyzerPresets.generated.swift). Вывод ограничен проверенной конфигурацией SwiftPM. Причины вне неё не исследованы. Для изоляции тестов манифест изменён только в копии. Внешние клиенты, нативное окно, цели ARMv6 и Embedded, реальные callback, DMA и оборудование не запускались.

**T03. Число resolver не измерено.** [Разбор CP2](../checkpoint-2/evidence.md) подтверждается чтением двух точек вызова — `capability(for:)` и [общий валидатор](../../../../Sources/GiftUIHostConfiguration/CheckedMVPHostConfigurationValidator.swift). Нужен замер от входа в полную сборку Pi, включая предварительные действия, до отчёта. Сбросить счётчик перед каждой попыткой. Ранний отказ графа ожидает 0, успешный путь 1, нарушение только endpoint 1. Чтение отчёта счётчик не меняет. Литерал в отчёте другого раннера не является замером.

## Как повторить локальный прогон

Из корня этой ревизии в zsh, с установленной проектной Swift 6.4 и заполненным локальным кэшем SwiftPM. Скрипт создаёт отдельную папку под .build. Первый тестовый вызов должен завершиться успешно. Второй намеренно проверяет две сильные гипотезы и на этой ревизии завершается с кодом 1. Путь копии печатается первой строкой.

```zsh
set -eu
D=$(mktemp -d "$PWD/.build/cp4.XXXXXX")
echo "$D"
mkdir -p "$D/Tests/ContractFixtures" "$D/.build"
cp Package.swift Package.resolved "$D/"
cp -R Sources "$D/"
cp -R Tests/*Tests "$D/Tests/"
cp -R Tests/ContractFixtures/SPEC012 "$D/Tests/ContractFixtures/"
cp -R .build/{workspace-state.json,checkouts,repositories} "$D/.build/"
cat >> "$D/Package.swift" <<'MANIFEST'
let tests = ["GiftUIHostConfigurationTests", "GiftUIPlatformRaspberryPiTests",
             "GiftUIDisplayCoreTests", "GiftUIBackendIntegrationTests", "GiftUIExecutionTests"]
package.products = []
package.targets.removeAll { target in
    (target.type == .test && !tests.contains(target.name)) ||
    target.type == .executable ||
    ["SignalAnalyzerTargetHost", "GiftUIRuntimeStatic", "GiftUIRuntimeDynamic", "SignalAnalyzerPresentation", "SignalAnalyzerHost", "SignalAnalyzerPresetHarness"].contains(target.name)
}
for target in package.targets where ["SignalAnalyzerTargetHost", "GiftUIHostConfigurationTests"].contains(target.name) {
    target.dependencies = ["GiftUI", "GiftUICapabilities", "GiftUIHostConfiguration", "GiftUIRasterCore",
                           "GiftUIReferenceTextResources", "GiftUIRenderCore", "GiftUIRuntimeCore",
                           "GiftUISurfaceCore", "GiftUITextResources", "GiftUIDisplayCore",
                           "GiftUIFailureCore", "GiftUIExecution", "GiftUIBackendIntegration"]
    target.sources = ["HostWakePacingControllerTests.swift", "HostNormalizedInputGateTests.swift"]
}
MANIFEST
cat > "$D/Tests/GiftUIPlatformRaspberryPiTests/Cp4Pi.swift" <<'SWIFT'
import GiftUI
import GiftUICapabilities
import GiftUIDisplayCore
import GiftUISurfaceCore
import GiftUIPlatformRaspberryPi
import Testing

private struct MemorySink: PiScreenFramebufferSink {
    let layout: PiScreenFramebufferLayout
    var dest = [UInt8](repeating: 0, count: 307200)
    mutating func presentRGB565BigEndian(
        bytes: UnsafeRawBufferPointer, regions: [PiScreenPayloadRegion],
        transform: PiScreenAspectFitTransform
    ) -> Bool {
        let l = layout
        return dest.withUnsafeMutableBytes { dst in
            PiScreenFramebufferProjection.present(bytes: bytes, regions: regions,
                transform: transform, layout: l, destination: dst)
        }
    }
}

@Test func cp4Projection() throws {
    let layout = try #require(PiScreenFramebufferLayout(width: 480, height: 320,
        bitsPerPixel: 16, bytesPerRow: 960, mappedBytes: 307200))
    let descriptor = try #require(RasterSurfaceDescriptor(
        bounds: Rect(origin: Point(x: 0, y: 0), size: Size(width: 240, height: 240)!)!,
        encoding: .rgb565BigEndian, bytesPerRow: 480, realization: .tiled,
        regionWidth: 240, regionHeight: 16))
    func draw(_ second: Int32?) throws -> [UInt8] {
        var target = try #require(PiScreenDisplayTarget(sink: MemorySink(layout: layout), layout: layout))
        guard case .reserved(let id) = target.reserveFrame(descriptor: descriptor,
            payloadCapacityBytes: 4, regionCapacity: 2) else {
            Issue.record("reserve failed")
            return []
        }
        let wrote = target.withWriter(for: id) { w in
            guard w.beginRegion(origin: Point(x: 0, y: 0), pixelCount: second == nil ? 2 : 1,
                encoding: .rgb565BigEndian),
                w.writePixel(mostSignificantByte: 0xF8, leastSignificantByte: 0)
            else { return false }
            if let x = second {
                guard w.endRegion(), w.beginRegion(origin: Point(x: x, y: 0),
                    pixelCount: 1, encoding: .rgb565BigEndian) else { return false }
            }
            return w.writePixel(mostSignificantByte: 7, leastSignificantByte: 0xE0)
                && w.endRegion() && w.finish()
        }
        try #require(wrote == true)
        let result = target.submitPayload(id)
        let output = Array(target.sink.dest[160..<166])
        print("CP4 second=\(String(describing: second)) result=\(result) bytes=\(output)")
        if second == 240 {
            #expect(result == .failureBeforeAcceptance(.transportUnavailable))
        } else {
            #expect(result == .completed)
            #expect(target.finishFrame(id) == .completed)
        }
        return output
    }
    let joined = try draw(nil)
    let split = try draw(1)
    let invalid = try draw(240)
    #expect(joined == split, "partition invariance hypothesis")
    #expect(invalid.allSatisfy { $0 == 0 }, "atomic failure hypothesis")
}
SWIFT
export CLANG_MODULE_CACHE_PATH="$D/clang-cache"
export SWIFTPM_MODULECACHE_OVERRIDE="$D/modules"
export PATH="$PWD/.toolchains/host/swift-6.4.0-RELEASE-osx/usr/bin:$PATH"
cp4_run_tests() {
    swift test --build-system native \
        --package-path "$D" --disable-sandbox --disable-automatic-resolution --skip-update \
        --cache-path "$D/.build" -j 6 --no-parallel \
        -Xswiftc -DGIFTUI_DYNAMIC_PROFILE -Xswiftc -DGIFTUI_CAPABILITY_INSTRUMENTATION "$@"
}
cp4_run_tests --skip cp4Projection
cp4_run_tests --skip-build --filter cp4Projection
```
