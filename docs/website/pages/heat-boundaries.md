---
title: Heat boundaries, joints and sensors
class: TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature
kind: component
summary: These components set a temperature or a heat flow at a heat port, join heat ports in another number or order, and measure temperature and heat flow.
limit: A boundary gives as much heat as the model asks for. `Temperature` has no largest power and `HeatFlow` no largest temperature, so check the other quantity in the result.
scope:
  code: Several ports, parallel parts, order, sensors
not_applicable:
  calculation: Each component is a balance. Nothing is divided in space or time.
  validation: The values are given by the user. There is nothing to measure.
checks:
- kind: code
  what: "Temperature of two heaters, each on three parallel walls, `HeatFlow_multi`, `ParallelFlow` and `CounterFlow` in reversed order"
  reference: Resistance of each path, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.BoundaryConditions.ParallelCounter_HeatAndMass
  vars: ["unitTests.x[5]", "unitTests.x[6]"]
  page: parallel-components
- kind: code
  what: "In the same model, heat of one wall into a cooler, `Temperature_multi`"
  reference: Balance, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.BoundaryConditions.ParallelCounter_HeatAndMass
  vars: ["unitTests.x[7]"]
  page: parallel-components
- kind: code
  what: "Signal shared by four, `Parallel_Real`"
  reference: Division, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.BoundaryConditions.ParallelCounter_HeatAndMass
  vars: ["unitTests.x[8]"]
  page: parallel-components
- kind: code
  what: "Temperature and heat flow where three sources meet, `Collector` and `Temperature` with input signals"
  reference: Resistances in parallel, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Convection_GivenCoefficients
  vars: ["unitTests.x[6]", "unitTests.x[7]"]
  page: given-coefficients
- kind: code
  what: "Temperature and heat flow where six sources meet in `Collector_2D`"
  reference: Resistances in parallel, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Resistances.Collector_Matrix
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: given-coefficients
- kind: code
  what: "Reading of `HeatFlowRate` for a heat flow that turns, and heat flows at both ends, which the sensor must not change"
  reference: Temperature difference over resistance, by hand
  test: TRANSFORMTest.HeatAndMassTransfer.Sensors_HeatAndTemperature
  vars: ["unitTests.x[1]", "unitTests.x[3]", "unitTests.x[4]"]
  page: utilities-and-sensors
- kind: code
  what: "Reading of `RelativeTemperature` with a difference that changes its sign"
  reference: Difference of the given temperatures
  test: TRANSFORMTest.HeatAndMassTransfer.Sensors_HeatAndTemperature
  vars: ["unitTests.x[2]"]
  page: utilities-and-sensors
not_covered: |
  - The input signals of `Temperature_multi` and `HeatFlow_multi`.
  - `Adiabatic`, `Adiabatic_multi` and the sensor `Temperature`, each of which is one equation.
---
## Choosing

| Case | Class |
| --- | --- |
| Fixed temperature, constant or from a signal | `Temperature`, `Temperature_multi` |
| Given heat flow, constant or from a signal | `HeatFlow`, `HeatFlow_multi` |
| No heat | `Adiabatic`, `Adiabatic_multi` |
| Many ports to one, all at the same temperature | `Collector` |
| A matrix of ports to one | `Collector_2D`. For more dimensions take an array of them and join these with a `Collector` |
| A row of ports to another row, in the same or the reversed order | `CounterFlow` |
| One modeled part out of $N$ equal ones | `ParallelFlow`; for a signal `Parallel_Real` |
| Temperature at a point | Sensor `Temperature` |
| Difference between two points | Sensor `RelativeTemperature` |
| Heat flow along a connection | Sensor `HeatFlowRate` |

The boundaries are in `HeatAndMassTransfer.BoundaryConditions`, the sensors in `HeatAndMassTransfer.Sensors`. The classes with `_multi` have `nPorts` ports, each with its own value.

## Equations

$T$ is the temperature and $Q$ the heat flow into the component at a port.

| Class | Equations |
| --- | --- |
| `Temperature` | $T = T_{set}$ |
| `HeatFlow` | $Q = -Q_{set}$ |
| `Adiabatic` | $Q = 0$ |
| `Collector` | $Q_b + \sum_i Q_{a,i} = 0$, $T_{a,i} = T_b$ |
| `Collector_2D` | $Q_b + \sum_{i,j} Q_{a,ij} = 0$, $T_{a,ij} = T_b$ |
| `ParallelFlow` | $Q_1 + N\, Q_n = 0$, $T_1 = T_n$ |
| `Parallel_Real` | $y = u/N$ |
| Sensor `Temperature` | $T_{out} = T$, $Q = 0$ |
| Sensor `RelativeTemperature` | $T_{rel} = T_a - T_b$, no heat |
| Sensor `HeatFlowRate` | $Q_{out} = Q_a$, $Q_a + Q_b = 0$, $T_a = T_b$ |

`CounterFlow` joins `port_a[i]` to `port_b[i]`, or to `port_b[n+1-i]` when `counterCurrent = true`.

## Assumptions and limits

- **Sign.** A positive `Q_flow` or `Q_flow_ext` of the boundary flows **into the connected component**. In the result, `port.Q_flow` of the boundary then is negative. A sensor `HeatFlowRate` is positive from `port_a` to `port_b`.
- **No storage and no resistance** in any of them. The sensors have no delay and take no heat.
- **Two fixed temperatures** cannot be connected directly. `Temperature` directly at a `UnitVolume`, or at another port that has the temperature of a volume, overrides the start temperature; with `FixedInitial` the run does not start. Put a resistance between them.
- **An open heat port** passes no heat, so it needs no `Adiabatic`. The component shows the intention.

## Use

### Values and signals

- With `use_port = true` the value comes from the input `T_ext` in K or `Q_flow_ext` in W, and the parameter is ignored. A signal in °C without a unit is taken as K.
- You can connect a block, or write an expression: `Q_flow_ext = 1500*min(1, time/60)`.
- **A jump of the temperature directly at a volume** changes the volume at once, and the heat for it is missing in the result (seen in OpenModelica). Put a resistance between them, or use a ramp.

### Reversed order

{{figure counter-order | Wall with four volumes and a stream with four volumes, joined by `CounterFlow`. The red lines are the connections.}}

Set `n` to the number of volumes. It does not follow from the connections, and the default is 0.

### Equal parts in parallel

Connect the side with the heat of all to `port_1` and the one modeled part to `port_n`. The other way around the heat is wrong by $N^2$ without a message. Components with a parameter `nParallel` of their own, such as pipes and walls, already carry the heat of all at their ports: connect them to each other directly, and to a part that stands for one through `ParallelFlow`. In a balance of the whole, multiply the heat of the one part by $N$; in the example the air takes three times the heat of `film`. The same joint for a [fluid](../../../Fluid/Pipes/parallelFlow.html) has its own page.

### Sensors

- `Temperature` and `RelativeTemperature` connect beside the path of the heat, `HeatFlowRate` into it.
- The outputs are in K and W. `iconUnit` and `precision` change only the number on the icon.

## Example

A heater that rises to 1500 W in one minute serves three equal steel plates of 1.6 kg and 0.05 m². One plate is modeled, cooled by air on both sides. Copy the model into a new file and run it.

{{code heat-boundaries.mo}}

After 120 s the plate is at 333.4 K. The sensor shows 500 W for one plate and the heater gives 1500 W. By hand: the time constant is 800/(100 · 0.1) = 80 s and the final rise 50 K, which gives a rise of 14.82 K at the end of the ramp and of 33.38 K at 120 s.
