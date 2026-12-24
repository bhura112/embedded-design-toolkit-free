---
name: datasheet-debug
description: Evidence-first debugging of MCU/peripheral/hardware behaviour (STM32 F1/H7, Renesas RA, RS485 transceivers, HC-12, sensors). Use when diagnosing why a peripheral, bus, clock, power mode, interrupt or external chip misbehaves, or when the user asks "why does the hardware do X". Every hardware claim must cite a datasheet / reference manual / errata section or be labelled a hypothesis.
---

# Datasheet-grounded debugging

Hardware bugs get "fixed" by guessing far too often. This skill forces every claim to be traceable.

## Rules

1. **Cite or label.** Every statement about hardware behaviour is either:
   - **[REF]** — backed by a document: `RM0008 §26.3.3 (USART CR1.TE)`, `DS5792 Table 7`, `ES0340 §2.10.1`, or a local PDF with page number; or
   - **[HYPOTHESIS]** — plus the exact measurement or register read that would confirm or kill it.
   Never present a hypothesis as fact.
2. **Check errata before blaming code.** For STM32 look up the device's errata sheet (ES-number) for the peripheral involved, and say so even if nothing matched.
3. **Read the hardware, not the HAL.** Confirm with live register values (stm32-gdb-mcp `read_peripheral_register` / jlink-mcp `read_peripheral` with an SVD) rather than trusting what the init code *intended*. Compare the read value field-by-field against the RM.
4. **Find local docs first.** Search the project for `docs/`, `*.pdf`, `*.ioc`, schematics. Use the schematic for actual pin/net wiring (e.g. RS485 DE/RE pin, HC-12 SET pin, pull-ups) instead of assuming.
5. **One variable at a time.** Each experiment changes one thing and states the expected result before running it.

## Workflow

1. **Symptom** — restate exactly what is observed, on which board/revision/firmware, and how reproducible.
2. **Signal path** — list each block between cause and symptom (clock → peripheral → GPIO AF → transceiver → cable → far end). Mark which ones have been verified.
3. **Hypotheses** — ranked table: `# | hypothesis | doc ref supporting it | test to confirm/kill | cost`.
4. **Test** — run the cheapest decisive test first (register read, serial capture via the `serial` MCP, scope/LA if the user has one). Record the raw result.
5. **Conclusion** — root cause with [REF] citations, the fix, and how the fix was verified on hardware.

## Common traps (STM32, RS-485, HC-12)

- **RS485 half-duplex:** DE must stay asserted until the *TC* (transmission complete) flag, not TXE — otherwise the last byte gets cut off. Check turnaround timing versus the slave's response delay, the bias/termination resistors, and CRC-16/Modbus byte order (low byte first).
- **HC-12:** AT mode needs SET held low *before* power-up / ≥40 ms; the baud rate in AT mode differs from transparent mode; FU modes change air rate and latency.
- **STM32F1:** AFIO remap; GPIO speed / open-drain settings; USART BRR on APB1 vs APB2 clock; the default RCC clock source after reset.
- **STM32H7 (dual core):** D-cache coherency with DMA buffers (MPU / clean/invalidate, buffer placement in the right SRAM domain), the VOS/VCORE scale vs the clock frequency, the HSEM/boot handshake between CM7 and CM4, and ISR priority vs FreeRTOS `configMAX_SYSCALL_INTERRUPT_PRIORITY`.
- **Watchdogs during a debug halt:** freeze IWDG/WWDG in DBGMCU, or halts will look like random resets.

## Output template

```
Symptom:
Verified path:            (✓ verified / ? unverified per block)
Hypotheses:               (table)
Evidence collected:       (raw reads / captures)
Root cause:  [REF ...]
Fix + hardware verification:
Open questions:
```
