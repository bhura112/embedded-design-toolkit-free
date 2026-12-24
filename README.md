# Embedded Design Toolkit (Free)

Three Claude Code skills for embedded engineers, by Bhura Malik.

| Skill | Use it for |
|---|---|
| `misra-freertos-review` | firmware code review: MISRA C:2012-oriented, ISR/RTOS rules, protocol parser robustness |
| `datasheet-debug` | hardware bugs: every claim needs a datasheet, reference manual or errata reference, or is labelled a hypothesis |
| `analog-worst-case` | tolerance, temperature and Monte Carlo analysis of dividers, ADC front ends, 4-20 mA loops |

## Install

**Windows:** clone the repo and double-click `install.cmd`.

**Linux / macOS:**
```bash
git clone https://github.com/bhura112/embedded-design-toolkit-free.git
cd embedded-design-toolkit-free
bash install.sh
```

The installer only copies the three folders in `skills/` to `~/.claude/skills`, replacing older copies of the same skills. Restart Claude Code, then ask for example "review this ISR" or "will this divider hold over temperature?".

## Pro version

A private Pro version adds a firmware analyzer with a single HTML report (MISRA, stack, complexity, memory, OWASP IoT), project support for STM32, Renesas, Microchip MPLAB X and `compile_commands.json` builds, register-lookup, Microchip and IoT MCP servers, CI templates, a schematic, PCB and Gerber review with power, thermal and EMC pre-checks, and Zephyr, ThreadX, functional-safety, IoT and board bring-up skills. It is not on sale yet; open an issue if you are interested.

## Before you rely on it

These skills guide a review; they don't certify anything. They are not a qualified tool for IEC 61508 or EN 50128 work.

## License

Free to use, including at work. Not for resale or republishing. See [LICENSE](LICENSE).
