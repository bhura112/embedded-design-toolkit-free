---
name: misra-freertos-review
description: Review embedded C firmware (STM32 HAL/LL, Renesas FSP, bare-metal or FreeRTOS) for MISRA C:2012-style issues, ISR/RTOS correctness, concurrency, memory and robustness bugs, without redesigning the user's architecture. Use for code review of firmware, PR review on STM32CubeIDE projects, or "review this ISR / task / driver".
---

# Firmware review: MISRA C:2012 + ISR/RTOS rules

Review the code the way it is built: keep the existing architecture, CubeMX structure and naming. Propose minimal, local fixes. Never move code out of `/* USER CODE BEGIN/END */` blocks in CubeMX-generated files, because regeneration would delete it.

## Severity

- **CRITICAL** — can crash, corrupt data, hang, or brick in the field (race, overflow, blocking in an ISR, an unchecked DMA length).
- **MAJOR** — wrong under some timing/input, or a clear MISRA *Required* violation with real risk.
- **MINOR** — style, an *Advisory* rule, maintainability.

Report each finding as: `file:line | severity | rule (e.g. MISRA 10.4 / ISR-3) | problem | concrete failure scenario | minimal fix`. Only report findings you can tie to a concrete failure or a specific rule. No generic advice.

## ISR rules (ISR-n)

1. No blocking calls in an ISR: no `HAL_Delay`, no blocking `HAL_UART_Transmit`, no `printf`, no `malloc`, and no FreeRTOS API without the `FromISR` suffix.
2. FreeRTOS `...FromISR` calls are legal only from IRQs with priority numerically ≥ `configMAX_SYSCALL_INTERRUPT_PRIORITY`. Check the NVIC priorities in `.ioc` / `MX_NVIC_Init`.
3. Variables shared between an ISR and the main loop/tasks must be `volatile`, and multi-byte or read-modify-write accesses need a critical section or atomic access (a 16-bit ring-buffer index on Cortex-M3 is atomic; a 64-bit counter is not).
4. Ring buffers: a single-producer/single-consumer design with power-of-two masking or an explicit full check. Make sure the head and tail are each written by only one side.
5. Clear the interrupt flags correctly, and handle the UART error flags (ORE/FE/NE): an uncleared ORE on STM32 stops RXNE from firing, so reception silently dies.
6. Keep ISRs short: defer work with flags, a queue, or a task notification.
7. HardFault/MemManage/BusFault/UsageFault handlers must capture the stacked frame and CFSR/HFSR/MMFAR/BFAR (for post-mortem analysis), not just loop forever.

## RTOS rules (RTOS-n)

1. Stack sizes: check `uxTaskGetStackHighWaterMark` usage or reason about deep call chains plus printf-family calls. Enable `configCHECK_FOR_STACK_OVERFLOW` and the malloc-failed hook.
2. Priority inversion: shared resources need mutexes (with inheritance), not binary semaphores.
3. No unbounded waits (`portMAX_DELAY`) on paths that need watchdog liveness. Each task should check in with a watchdog supervisor.
4. Locks: always taken in a consistent order, and no blocking calls while one is held.
5. Use timers or queues for timing, not busy loops.

## MISRA C:2012 focus (the rules with the highest value for this code)

- 10.x essential types: implicit narrowing and signed/unsigned mixing (`uint8_t` arithmetic promoted to `int`, shifts on signed values).
- 11.x pointer casts, especially casting buffers to structs (alignment and packing).
- 12.2 shift amount within range; 13.x side effects in conditions.
- 14.3 / 2.1 dead or invariant conditions; 15.7 `else` after `else if`; 16.x `switch` with a `default` and a `break`.
- 17.7 return values not ignored: HAL status codes must be checked.
- 18.1 array/buffer bounds: every index derived from received bytes (RS485/HC-12 frames) must be range-checked **before** use.
- 21.x no `malloc`/`free` after init, no `<stdio.h>` in production paths.
- 8.x keep the scope tight (`static` for file-local items) and add a prototype for every external function.

State that this is a MISRA-*oriented* review, not a certified compliance check. Recommend running cppcheck with the MISRA addon (`cppcheck --addon=misra`) when it's available.

## Protocol/input robustness (common in these projects)

- Frame parsers: check the length before reading, verify CRC-16/Modbus over the exact byte range, add an inter-byte timeout to resync, and survive garbage and partial frames.
- Address/command fields: use a whitelist of accepted values; never index tables directly with them.
- After a timeout or error, the state machine must return to a known idle state.
