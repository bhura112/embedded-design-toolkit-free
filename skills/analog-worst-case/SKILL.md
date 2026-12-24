---
name: analog-worst-case
description: Worst-case, tolerance, temperature and drift analysis of analog circuits — dividers, ADC front ends, current-sense, 4–20 mA loops, op-amp gain stages, RC filters, regulator feedback, LED/transistor bias. Use when sizing components, checking an ADC reading's accuracy, or asking "will this circuit still work across tolerance and temperature".
---

# Analog worst-case analysis

The goal is a number with error bounds, not "should be fine".

## Method

1. **Define the requirement.** What output must stay within which limits (for example, an ADC code within ±1 % of full scale, or a comparator trip point between 2.9 V and 3.1 V)?
2. **List every parameter** with its nominal value, tolerance, temperature coefficient, and aging/drift where relevant:
   resistors (1 % / 100 ppm typical for thick film), capacitors (X7R −15 %…+15 % over temperature plus DC-bias derating), Vref (initial accuracy plus tempco), op-amp Vos/Ib/drift, ADC INL/offset/gain error, and supply range.
   Take values from the actual part's datasheet (cite it). Look parts up with pcbparts `jlc_get_part` when the BOM has LCSC numbers.
3. **Analytical worst case (EVA).** Push each parameter to the extreme that moves the output in the bad direction. Use partial derivatives / sensitivity, and state which direction each one goes.
4. **Statistical (RSS / Monte Carlo).** Compute the RSS for a realistic spread. When a SPICE MCP (ltspice-mcp, spicebridge) is installed, run a Monte Carlo of at least 1000 runs and report the min/max/σ. Otherwise run a Python Monte Carlo (numpy, uniform distributions for tolerances, ±3σ normal where the datasheet gives a sigma).
5. **Temperature.** Evaluate at Tmin, 25 °C and Tmax of the product's rating (industrial is −40…+85 °C; railway is EN 50155 OT classes).
6. **Verdict.** Compare the worst case and the 3σ case against the requirement. Report the margin and the top 3 contributors. Suggest the cheapest change that closes any gap (for example, a 0.1 % resistor only where the sensitivity is highest).

## Ready formulas

- Divider Vout = Vin·R2/(R1+R2); worst-case high = R1 at its minimum and R2 at its maximum.
- STM32 ADC: also count Vref accuracy, source impedance vs sampling time (RAIN max formula in the datasheet), and the sampling-capacitor kickback.
- 4–20 mA: the burden voltage across the loop resistance and the shunt has to fit inside the minimum supply minus the transmitter compliance voltage.
- RC: τ tolerance = R tolerance + C tolerance (plus C over temperature and DC bias).
- Regulator FB: Vout = Vref·(1+R1/R2); include the Vref tolerance from the datasheet.

## Output

Show a table of `parameter | nominal | min | max | sensitivity | contribution`, then the EVA result, the RSS / Monte-Carlo result, the requirement, the margin, the verdict, and the recommended changes. Include the Python or SPICE netlist used, so the result is reproducible.
