---
title: Point kinetics of a reactor
class: TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased
kind: component
summary: This model calculates the fission power of a reactor from its reactivity, with delayed neutrons, temperature feedback, decay heat and fission products such as xenon. It is for fuel that stays in place. A second model on this page is for fuel that flows, such as a molten salt.
limit: One value of power stands for the whole core. Its shape in space stays as you give it, also when a control rod moves.
scope:
  code: Steps of reactivity, feedback, absorbers, neutron source, decay heat
  calculation: No refinement of the time step recorded
  validation: Delayed neutrons lost by flowing fuel, one reactor
none:
  calculation: No refinement of the time step has been recorded. Nothing is divided in space, so only the error in time is left. Repeat the run with a tenfold smaller solver tolerance and compare the power.
checks:
- kind: code
  what: "Fission power up to 10 s after a step of reactivity of +0.0025 and of -0.005, six groups of precursors"
  reference: Exact solution, the seven roots of the inhour equation
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_Inhour
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: reactor-kinetics
- kind: code
  what: "The same with `PointKinetics_L1_atomBased_external` and precursors in four volumes of seven parallel channels"
  reference: The same exact solution
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_Inhour
  vars: ["unitTests.x[3]", "unitTests.x[4]"]
  page: reactor-kinetics
- kind: code
  what: "Fission power after a step of +0.0025 that two feedbacks make together"
  reference: The same exact solution
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_ReactivityTerms
  vars: ["unitTests.x[1]"]
  page: reactor-kinetics
- kind: code
  what: "The same step made by an input and an absorber beside the fuel, with the xenon of long operation present"
  reference: The same exact solution, which leaves out the small change of the xenon in 10 s
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_ReactivityTerms
  vars: ["unitTests.x[2]"]
  page: reactor-kinetics
- kind: code
  what: "Fission power, and power with the decay heat of eleven groups, over 40 s with xenon, a feedback, a neutron source and changed fraction of delayed neutrons and generation time"
  reference: The same balances, integrated outside Modelica
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_SparseAndDense
  vars: ["unitTests.x[6]", "unitTests.x[7]"]
  page: reactor-kinetics
- kind: code
  what: "Reactivity with two absorbers in the coolant beside the fuel"
  reference: Absorption over neutrons from fission, by hand
  test: TRANSFORMTest.Nuclear.ReactorKinetics.CoolantAbsorber_FuelVolume
  vars: ["unitTests.x[5]"]
  page: reactor-kinetics
- kind: code
  what: "Share of the delayed neutrons still to come 0 to 100 s after the fissions, `precursorGroups_6_FLiBeFueledSalt`"
  reference: ENDF/B-VII.0, as tabulated in [Zhou2015]
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DataRecords_Sources
  vars: ["unitTests.x[1]"]
  page: reactor-kinetics
- kind: code
  what: "The same, `precursorGroups_6_TRACEdefault`"
  reference: The groups of Keepin, as tabulated in [Zhou2015]
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DataRecords_Sources
  vars: ["unitTests.x[2]"]
  page: reactor-kinetics
- kind: code
  what: "Largest relative difference of precursors and decay heat after a power history that contains the decay heat: a rise with two ramps, a shutdown after a year, steady power"
  reference: The same equations, integrated outside Modelica
  test: TRANSFORMTest.Nuclear.ReactorKinetics.Functions.PowerHistory_DecayHeat
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: reactor-kinetics
- kind: code
  what: "The same after a history of the fission power with a rise in 0.5 s and a step"
  reference: The same equations, integrated along the history
  test: TRANSFORMTest.Nuclear.ReactorKinetics.Functions.PowerHistory_Steps
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: reactor-kinetics
- kind: code
  level: system
  what: "`PointKinetics_L1_atomBased_external` in a circuit of molten salt: reactivity lost because the salt carries precursors out of the core"
  reference: Exact solution for salt that flows without mixing
  test: TRANSFORMTest.Experiments.MoltenSalt_PumpStartStop
  vars: ["channels.loss", "vessel.loss"]
  page: experiments/molten-salt-pump
- kind: code
  what: "Power after fuel starts to flow through three volumes whose neutrons are worth different amounts (`SF_importance`)"
  reference: "Neutrons counted with their worth, written separately and integrated outside Modelica"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_NeutronWorth
  vars: ["unitTests.x[1]", "unitTests.x[3]"]
  page: reactor-kinetics
- kind: code
  what: "Decay heat of `decayHeat_94_ANS` from 1 s to 1e9 s after a fission of U-235, U-238, Pu-239 and Pu-241, and after long operation of a mixture"
  reference: "Sums of the terms of the standard, calculated outside Modelica. Terms of U-235 and Pu-239: [LA7452]; of U-238 and Pu-241: the subroutine NACHW of the reactor code VSOP (Forschungszentrum Jülich), which follows the standard DIN 25485"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_Standard
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: reactor-kinetics
- kind: code
  what: "The same after a fission, 1 s to 1e7 s, against all fission products"
  reference: "Yields and decay data of ENDF/B-VIII.0"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_Standard
  vars: ["unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  note: "The largest differences are 9 % for U-235, 10 % for U-238, 7 % for Pu-239 and 3 % for Pu-241."
  page: reactor-kinetics
- kind: code
  what: "Decay heat while plutonium replaces uranium in the fuel, then after a shutdown (first row); decay heat after one year of operation given with `use_history` (second row)"
  reference: "Exact solution, calculated outside Modelica"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DecayHeat_ShareChange
  vars: ["unitTests.x[1]", "unitTests.x[2]"]
  page: reactor-kinetics
- kind: code
  what: "Fission power through two days below critical with a neutron source, and its rise afterwards"
  reference: "Matrix exponential, calculated outside Modelica"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_LongShutdown
  vars: ["unitTests.x[1]"]
  unit: powers of ten
  page: reactor-kinetics
- kind: code
  what: "Power at which a small core settles without shutdown after a loss of flow, a warmer inlet and added reactivity"
  reference: "Balance with integral coefficients, by hand"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_ReactivityBalance
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: reactor-kinetics
- kind: validation
  level: system
  what: "The same circuit near zero power, only the graphite channels counted as core: share of the loss that is left 5 to 70 s after the fuel pump stops"
  reference: Movement of the control rod in the Molten Salt Reactor Experiment [ORNL4233]
  test: TRANSFORMTest.Experiments.MoltenSalt_PumpStartStop
  vars: [share_channels]
  scale: 100
  unit: "% of the loss with the pump running"
  page: experiments/molten-salt-pump
- kind: validation
  level: system
  what: "The same circuit with the pump running: reactivity lost"
  reference: Measured loss, 0.212 % [ORNL4233]
  test: TRANSFORMTest.Experiments.MoltenSalt_PumpStartStop
  result: "0.284 % when only the graphite channels count as core, 0.117 % when the plenums count fully as well, 0.25 to 0.28 % when a neutron counts as much as the flux where it is born, depending on the shape of the flux along the channels. After the pump starts, the calculated loss comes about 3 s too early."
  page: experiments/molten-salt-pump
not_covered: |
  - The decay heat of the standard, against a measurement.
  - A power transient of a reactor, against a measurement.
  - Decay heat of `decayHeat_11_TRACEdefault`, against a standard or a measurement.
  - A step of reactivity above the fraction of delayed neutrons.
references:
- {key: Zhou2015, text: "H. Zhou and others. *Measurements of effective delayed neutron fraction in a fast neutron reactor using the perturbation method.* arXiv:1510.06276, 2015. Table 5."}
- {key: Wade1988, text: "D. C. Wade and Y. I. Chang. *The Integral Fast Reactor concept: physics of operation and safety.* Nuclear Science and Engineering 100, 1988, 507-524."}
- {key: LA7452, text: "J. L. Yarnell, P. J. Bendt. *Calorimetric Fission Product Decay Heat Measurements for 239Pu, 233U, and 235U.* LA-7452-MS (NUREG/CR-0349), Los Alamos Scientific Laboratory, 1978. Tables XI and XII list the terms of the standard."}
- {key: ORNL4233, text: "B. E. Prince, S. J. Ball, J. R. Engel, P. N. Haubenreich, T. W. Kerlin. *Zero-Power Physics Experiments on the Molten-Salt Reactor Experiment.* ORNL-4233, Oak Ridge National Laboratory, 1968. Section 3.6, Table 2, Figures 22 to 24."}
---
## Choosing

| Case | Class |
| --- | --- |
| Fuel that stays in place | `PointKinetics_L1_powerBased`: the model balances precursors, decay heat and fission products itself |
| Fuel that flows | `PointKinetics_L1_atomBased_external`: the fluid volumes balance precursors, fission products and tritium |
| Fuel that stays in place, start from a changing power before time 0 | `use_history = true`, which calls the function `Initial_powerBased_powerHistory` |
| Your own shares of isotopes from numbers of which only the ratios count | The function `normalizedShares` |

The other classes are data. Choose them as `Data` and `Data_DH`:

| Record | Content |
| --- | --- |
| `precursorGroups_6_TRACEdefault` | Default. Six groups, fraction of delayed neutrons 0.006488, shortest-lived group first |
| `precursorGroups_6_FLiBeFueledSalt` | Six groups of U-235, 0.0065, longest-lived group first. Nothing in it depends on the salt. |
| `precursorGroups_1_userDefined` | One group with your values |
| `decayHeat_0` | Default. No decay heat |
| `decayHeat_11_TRACEdefault` | Eleven groups, together 7.0 % of the fission power after long operation |
| `decayHeat_94_ANS` | Standard ANSI/ANS-5.1: choose the shares of the fissions in U-235, U-238, Pu-239 and Pu-241. With U-239 and Np-239 if you give their number |

## Equations

### Power and delayed neutrons

The fission power $Q$ follows the reactivity $\rho$. Precursors are fission products that give off a delayed neutron when they decay. They are sorted into groups $j$ with the fraction $\beta_j$ and the decay constant $\lambda_j$:

$$\frac{d Q}{d t} = \frac{\rho - \beta}{\Lambda}\, Q + \sum_j \lambda_j C_j + \frac{Q_{ext}}{\Lambda}$$

$$\frac{d C_j}{d t} = \frac{\beta_j}{\Lambda}\, Q - \lambda_j C_j$$

$\beta$ (`Beta`) is the effective fraction of all delayed neutrons and $\Lambda$ (`Lambda_start`) the prompt neutron generation time. $C_j$ (`Cs`) is the amount of precursors, in watts. A source of $S$ neutrons per second enters as $Q_{ext} = S\, w_f/\bar\nu$ (`Q_external`), with the energy $w_f$ and the number of neutrons $\bar\nu$ of one fission.

### Reactivity

$$\rho = \rho_{input} + \sum_k \alpha_k (x_k - x_{k,ref}) + \sum_i (\rho_i - \rho_{i,start}) + \sum_m \rho_m$$

The terms are the input `rho_input`, linear feedbacks (`alphas_feedback`, `vals_feedback`, `vals_feedback_reference`), the fission products $i$ with their change from the value at `mCs_start`, and other absorbers $m$, such as boron in the coolant, with their full value.

### Decay heat

$$\frac{d E_n}{d t} = f_n Q - \lambda_n E_n, \qquad Q_{total} = Q + \sum_n \lambda_n E_n$$

$f_n$ is the share of the group $n$, given as a fraction of the fission power.

The standard gives the heat $t$ seconds after a fission of the isotope $k$ as a sum of 23 terms, $\sum_n \alpha_{kn} e^{-\lambda_{kn} t}$. With the shares $x_k$ of the fissions (`fissions`) and the total energy $W_k$ of a fission (`ws_total`), each term is a group with

$$f_{kn} = \frac{x_k\, \alpha_{kn}/\lambda_{kn}}{w_f}, \qquad w_f = \sum_k x_k \Big( W_k - \sum_n \frac{\alpha_{kn}}{\lambda_{kn}} \Big)$$

U-238 that captures a neutron becomes U-239, which decays to Np-239 and then to Pu-239. With $R$ captures per fission (`captures`), the energies $e_1$ and $e_2$ of the two decays and their constants $\lambda_1$ and $\lambda_2$, this chain is two more groups:

$$f_1 = \frac{R}{w_f} \Big( e_1 - \frac{e_2 \lambda_2}{\lambda_1 - \lambda_2} \Big), \qquad f_2 = \frac{R}{w_f}\, \frac{e_2 \lambda_1}{\lambda_1 - \lambda_2}$$

### Fuel that flows

$N_{ij}$ (`mCs`) are the atoms of the precursor group $j$ in the volume $i$ of the core, and $s_i$ (`SF_Q_fission`) is the share of this volume in the power:

$$\frac{d Q}{d t} = \frac{\rho - \beta}{\Lambda}\, Q + \frac{w_f}{\Lambda \bar\nu} \Big( \sum_{i,j} g_i \lambda_j N_{ij} + S \Big)$$

$$G_{ij} = \beta_j \frac{\bar\nu}{w_f}\, s_i Q - \lambda_j N_{ij}$$

The weight $g_i$ (`weights_importance`) follows from the worth $I_i$ (`SF_importance`) of a neutron born in the volume $i$, over the mean worth of a fission neutron:

$$g_i = \frac{I_i \sum_k s_k}{\sum_k I_k s_k}$$

The reactivity of the fission products and tritium contributors in a volume counts with the same weight. The source $G_{ij}$ (`mC_gens`) goes to the fluid volumes, which add what the flow brings and takes away.

## Assumptions and limits

- **One point.** A rod that moves changes the power of the whole core by the same factor. The local peak beside it is not calculated.
- **Constant coefficients.** `Beta`, `Lambda` and the feedback coefficients do not change with burnup or temperature unless you change them through the inputs (`dBeta`, `dLambda`, `alphas_feedback`).
- **Worth of a neutron.** With flowing fuel, a neutron counts the same in every volume that you give to the model, unless you set `SF_importance`. It weights the delayed neutrons and the absorption by fission products, not the feedbacks (put their shape into `alphas_feedback`) and not `N_external`, which counts as average fission neutrons. Without a calculation of the adjoint flux, the fission rate per volume of fuel is a first estimate. The worth stays constant while the power changes.
- **Shares.** The shares `alphas` of the groups, `SF_Q_fission`, and the shares of fissile isotopes and fission types must each add up to 1. Only for `alphas` there is no warning at the start. Of the shares `fissions` in `decayHeat_94_ANS` only the ratios count: the function `normalizedShares` divides them by their sum.
- **Decay heat data.** Without a history the run starts with the decay heat of endless operation, too much for long times after shutdown: for U-235 1.4 times too high 30 days and 3.6 times one year after a shutdown that follows three years of operation. `decayHeat_94_ANS` holds the terms of 1979, with U-238 and Pu-241 from the reactor code VSOP. Later editions differ by up to 9 % (U-238) from one year after shutdown. `decayHeat_11_TRACEdefault` has no groups for U-239 and Np-239, which add heat in fuel with U-238. `decayHeat_94_ANS` leaves out two parts of the standard: the neutrons that fission products absorb, which raise the heat, and its uncertainties. Neither contains Pu-238, Am-241 and Cm-244, which give much of the heat years after shutdown.
- **Power close to zero.** Without a neutron source the power falls towards zero after a shutdown. Below the error of the solver its sign is random, and the reactor may not start again. See [long shutdown](#long-shutdown).

## Use

### Size of a step

{{figure reactivity-step | Power after a step of reactivity from a steady state without feedback, with the default data `precursorGroups_6_TRACEdefault`. 1 pcm is a reactivity of 0.00001. The figure uses the exact solution of the equations.}}

For a step well below `Beta`, the power first rises within milliseconds by about the factor $\beta/(\beta - \rho)$, the dashed line. After that the delayed neutrons set the pace. Close to `Beta` and above it this estimate fails, and the generation time decides: use the right `Lambda_start` and an output interval that shows the rise.

### Settings for the reactivity

- `rho_input` is a plain fraction. 100 pcm is 0.001, and one dollar is the value of `Beta`.
- A feedback with a negative coefficient lowers the reactivity when its value rises. The default reference value is 1, so set `vals_feedback_reference` for every feedback. For a steady start it is the value at the start power.
- An absorber in `mCs_add` counts in full from the start. Give a `rho_input` that offsets it.
- Fission products need `V`, the volume of the fuel, and `SigmaF_start`, the macroscopic fission cross-section in it. Both have defaults that belong to no reactor. See [fission products](Reactivity/FissionProducts.html).

### Start

The history and the start values of long operation belong to `PointKinetics_L1_powerBased`. With flowing fuel, the fluid volumes set the precursors and products at the start, and `Q_fission_start` is `Q_nominal` by default.

- Set `energyDynamics = FixedInitial`. The run then begins at `Q_fission_start` with the precursors, the decay heat and the fission products of long operation at this power. It is steady if `rho` is 0 and no source is present, with fission products at equilibrium (the default, not with `t_operation`). With `precursorGroups_6_TRACEdefault` and no feedback a slow fall remains, by the factor e in 150 days, because its shares add up to 0.999999.
- Do not use `SteadyStateInitial` without a neutron source or a feedback that depends on the power. Nothing else sets the level of the power, and it can start at zero, with a warning.
- **After a change of power:** set `use_history = true` and list time in s and fission power in W in `history`. If the power contains the decay heat, set `includeDH = true`. Let the history begin long before the event, because it starts without precursors and decay heat. Set `Q_fission_start` to its last fission power. Give steps as two rows with the same time. Times that fall stop the run with a message. The history does not set the fission products: give their atoms in `mCs_start`.
- **Slow transients:** `energyDynamics = SteadyState` with `traceDynamics = FixedInitial` replaces the fast jump by its end value. Set `decayheatDynamics` too, because both follow `energyDynamics` by default.

### Long shutdown

Give `Q_external` when the reactor stays below critical for more than some minutes. Every reactor has a source, at least the spontaneous fission of its fuel. The power then settles at

$$Q = \frac{Q_{ext}}{-\rho}$$

and rises from there when the reactivity becomes positive. Without a source it falls until the error of the solver exceeds it. It can then be negative, or stay near zero although the reactivity is positive. A warning appears when the power is below minus one millionth of `Q_nominal`, or when the reactivity is positive without a source while the power is below one billionth of `Q_nominal`.

### Decay heat over time

The example `DecayHeat_Comparison` shows the records from 1 s to 300 years after three years of operation, as a share of the fission power:

| Time after shutdown | `decayHeat_11_TRACEdefault` | Standard, U-235 | Standard, 20 % U-235, 20 % U-238, 50 % Pu-239, 10 % Pu-241, 0.6 captures |
| --- | --- | --- | --- |
| 1 s | 6.22 % | 6.45 % | 6.17 % |
| 1 min | 3.66 % | 3.58 % | 3.57 % |
| 1 h | 1.27 % | 1.32 % | 1.34 % |
| 1 day | 0.44 % | 0.47 % | 0.55 % |
| 30 days | 0.14 % | 0.15 % | 0.14 % |
| 1 year | 0.023 % | 0.024 % | 0.03 % |
| 30 years | 0.0019 % | 0.0021 % | 0.0015 % |
| 300 years | 3e-06 % | 3.4e-06 % | 2.7e-06 % |

The standard was made for up to 1e9 s, about 30 years. The values for 300 years only show what remains of the groups.

`decayHeat_94_ANS` adds 94 states. They are linear and cost little, but use the eleven groups if the difference does not matter. For shares that change with time, give the kinetics `defs_dh = y*(data_end.efs - kinetics.data_DH.efs)` with a second record `data_end` and the name `kinetics` of your model. `y`, the share of the fission energy that belongs to the end, goes from 0 to 1.

With fission products the energy of a fission changes too: from pure U-235 to pure Pu-239 it rises by 6 %, and the neutron flux falls by as much. Give `w_f_start = kinetics.data_DH.w_f` and `dw_f = 1/((1 - y)/w_f_start + y/data_end.w_f) - w_f_start`, and let the yields (`fissionSources`) follow as well.

### Reactivity balance by hand

For a reactor that answers a disturbance without rods, the integral method [Wade1988] estimates the power $P$ at which it settles with the flow $F$, both relative to their nominal values:

$$0 = A\,(P - 1) + B\,\Big(\frac{P}{F} - 1\Big) + C\, \Delta T_{in} + \rho_{input}$$

With fuel, coolant and inlet feedbacks $\alpha_f$, $\alpha_c$ and $\alpha_{in}$, the fuel $\Delta T_f$ above the coolant and the coolant rise $\Delta T_c$ at nominal power, $A = \alpha_f \Delta T_f$, $B = (\alpha_f + \alpha_c)\,\Delta T_c/2$ and $C = \alpha_f + \alpha_c + \alpha_{in}$. The kinetics needs no such coefficients: give it the same feedbacks and the temperatures of the model, and it settles at the same power. On the way there the balance is wrong, because it leaves out the delayed neutrons and the heat stored in the fuel.

### Heat

- `Q_nominal` contains the decay heat: in `PointKinetics_L1_powerBased` the fission power starts by default at `Q_nominal/(1 + sum(efs))`. Heat the fuel with `Q_total`. With `specifyPower = true`, `Q_fission_input` is the fission power alone, and its default is all of `Q_nominal`.
- With decay heat groups, `w_f_start` must be the energy of a fission without the decay heat. With the usual 200 MeV and the eleven groups, enter 200/1.07 = 187 MeV. Otherwise the calculated neutron flux is about 7 % too low.
- Decay energies in the fission product data are not added to `Q_total`.

### Connection to the salt

- Add `mC_gens`, `fissionProducts.mC_gens` and `fissionProducts.mC_gens_TR` to the volumes of the core. They already contain the decay. Volumes outside the core need the decay from you.
- Give `mCs`, `mCs_FP`, `mCs_TR` and `Vs` for all parallel channels together.
- Take `Beta` without the loss by the flow; the balances of the volumes add this loss. The steady reactivity is then above zero, because some delayed neutrons are born outside the core. Fission products count in full here, not with their change.
- `Qs` contains the fission power and the part of the decay heat that stays in place. Add `fissionProducts.Qs_far`, the gamma rays, where they are absorbed. Leave this decay heat out of `w_f_start`.
- The library has a worked circuit, `TRANSFORM.Nuclear.ReactorKinetics.Examples.PointKinetics_Drift_Test_flat`. It also shows how the medium gets the names of its substances in a way that works in OpenModelica.

## Example

A control rod adds 100 pcm to a reactor of 100 MW at 10 s. The fuel becomes hotter, and its negative temperature coefficient ends the rise. Copy the model into a new file and run it.

{{code point-kinetics.mo}}

The power jumps to 118.7 MW within half a second and settles at 112.5 MW, with the fuel at 940 K. By hand: the feedback makes up for the rod at a fuel temperature 0.001/0.000025 = 40 K higher, and 360 K instead of 320 K between fuel and coolant carry 12.5 % more power.

## Implementation

- **Stiffness.** The prompt neutrons react within `Lambda/(Beta - rho)`, about 1.5 ms with the default values, the precursors within seconds to minutes. Use a stiff solver, such as DASSL.
- **Power history.** Between two points of the history the fission power is linear, also with `includeDH = true`, and the function uses the exact solution for it.
