---
title: Point kinetics with a list of isotopes
class: TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.PointKinetics_L1_powerBased_sparseMatrix
kind: component
summary: This model calculates the fission power of a reactor and the amounts of the isotopes in its fuel, the fissile ones included. The neutron flux follows from the atoms of the fuel, so fuel that is used up raises the flux at the same power. The data list only the reactions that exist, which keeps long lists of isotopes small.
limit: The loss of fuel does not lower the reactivity by itself. Give the effect of burnup on the reactivity as an input.
scope:
  code: Fuel use, xenon, steps of reactivity, energy from capture
  calculation: No refinement of the time step recorded
  validation: None
none:
  calculation: No refinement of the time step has been recorded. Nothing is divided in space, so only the error in time is left. Repeat the run with a tenfold smaller solver tolerance and compare power and amounts.
  validation: No comparison with a measurement is recorded. Compare the amounts with a burnup calculation for your fuel and spectrum before you use them for a decision.
checks:
- kind: code
  what: "Power after fuel starts to flow through three volumes whose neutrons are worth different amounts (`SF_importance`), with energy from captures"
  reference: "Neutrons counted with their worth, written separately and integrated outside Modelica"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_NeutronWorth
  vars: ["unitTests.x[2]", "unitTests.x[4]"]
  page: reactor-kinetics
- kind: code
  what: "Fission power, power with decay heat, and reactivity over 40 s with xenon, a feedback, a neutron source and changed fraction of delayed neutrons and generation time"
  reference: The same balances, integrated outside Modelica
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_SparseAndDense
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: reactor-kinetics
- kind: code
  what: "The same: atoms of Xe-135 and precursors of the third group"
  reference: The same integration
  test: TRANSFORMTest.Nuclear.ReactorKinetics.PointKinetics_SparseAndDense
  vars: ["unitTests.x[4]", "unitTests.x[5]"]
  page: reactor-kinetics
- kind: code
  what: "I-135, Xe-135 and the reactivity of xenon in fresh fuel, at full power, half power and after shutdown, balanced outside the model"
  reference: Exact solution, matrix exponential of the isotope chain
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_DecayChain
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]"]
  page: reactor-kinetics
- kind: code
  what: "The same: near and far decay heat"
  reference: The same exact solution
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_DecayChain
  vars: ["unitTests.x[4]", "unitTests.x[5]"]
  page: reactor-kinetics
- kind: code
  what: "U-235 left in a volume that uses up its fuel"
  reference: The same exact solution
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_DecayChain
  vars: ["unitTests.x[6]"]
  page: reactor-kinetics
- kind: code
  what: "The same operation in a model with its own balance and constant fuel, from equilibrium: Xe-135, its reactivity and the decay heat"
  reference: The same exact solution
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_DecayChain
  vars: ["unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: reactor-kinetics
- kind: code
  what: "Start in steady state with constant fuel, then a fall of the power from 30 to 12 MW: Te-135, I-135, Xe-135, reactivity and flux"
  reference: Exact solution, matrix exponential
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_SteadyStart
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: reactor-kinetics
- kind: code
  what: "`PointKinetics_L1_atomBased_external_sparseMatrix` in three volumes after a step of reactivity: power, reactivity and precursors"
  reference: The same balances, integrated outside Modelica
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_AtomBased
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]"]
  page: reactor-kinetics
- kind: code
  what: "The same: sources of Xe-135 and of U-235"
  reference: The same integration
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_AtomBased
  vars: ["unitTests.x[6]", "unitTests.x[7]"]
  page: reactor-kinetics
- kind: code
  what: "The same model with energy from the capture of neutrons, two volumes with a neutron source: power, energy per neutron, precursors and loss rate of U-235"
  reference: The same kind of integration
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_CaptureEnergy
  vars: ["unitTests.x[1]", "unitTests.x[2]", "unitTests.x[3]", "unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]"]
  page: reactor-kinetics
- kind: code
  what: "`Initial_FissionProducts` for twelve products in a row, three of which also absorb neutrons"
  reference: Production equals loss, by hand
  test: TRANSFORMTest.Nuclear.ReactorKinetics.FissionProducts_LongChain
  vars: ["unitTests.x[4]", "unitTests.x[5]", "unitTests.x[6]", "unitTests.x[7]", "unitTests.x[8]", "unitTests.x[9]"]
  page: reactor-kinetics
- kind: code
  what: "The same function for two isotopes that turn into each other, by capture and by decay, up to 90 % of the first one lost by capture"
  reference: "Balance of the two isotopes, by hand"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.EquilibriumAmounts_Loop
  result: "Agrees within 10⁻⁶"
  page: reactor-kinetics
- kind: code
  what: "Change of the reactivity since the start at 14 MW, with xenon and iodine present and the fuel used up slowly"
  reference: "The same balances, integrated outside Modelica"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_ReactivityChange
  result: "Agrees within 10⁻⁵"
  page: reactor-kinetics
- kind: code
  what: "The same: mass of Te-135 and I-135"
  reference: "The same integration, with the atomic masses of AME2020"
  test: TRANSFORMTest.Nuclear.ReactorKinetics.SparseMatrix_ReactivityChange
  result: "Agrees within 10⁻⁵"
  page: reactor-kinetics
- kind: code
  what: "Energy of the electrons and of the gamma rays along the chain of `Isotopes_TeIXeU`"
  reference: Evaluated nuclear data [ENDF]
  test: TRANSFORMTest.Nuclear.ReactorKinetics.DataRecords_Sources
  vars: ["unitTests.x[21]", "unitTests.x[22]"]
  page: reactor-kinetics
not_covered: |
  - Amounts of isotopes against a burnup code or a measurement.
  - More than one fissile isotope in the list.
  - Balances of more than four isotopes over time.
references:
- {key: ENDF, text: "D. A. Brown and others. *ENDF/B-VIII.0: The 8th Major Release of the Nuclear Reaction Data Library.* Nuclear Data Sheets 148, 1, 2018."}
---
## Choosing

| Case | Class |
| --- | --- |
| Fuel that stays in place, with a list of its isotopes | `PointKinetics_L1_powerBased_sparseMatrix` |
| Fuel that flows, with a list of its isotopes | `PointKinetics_L1_atomBased_external_sparseMatrix` |
| Constant flux at constant power; no fuel use | [`PointKinetics_L1_powerBased`](../PointKinetics_L1_powerBased.html) |

Choose the isotope model as `Reactivity`:

| Class | For |
| --- | --- |
| `Isotopes_sparseMatrix`, `Isotopes_withDecayHeat_sparseMatrix` | Fuel that stays in place, without and with decay heat |
| `Isotopes_external_sparseMatrix`, `Isotopes_external_withDecayHeat_sparseMatrix` | Fuel that flows, without and with decay heat |

Choose the data as `Data` of the isotope model:

| Record | Content |
| --- | --- |
| `Isotopes_TeIXeU` | Te-135, I-135, Xe-135 and U-235 with cross-sections for neutrons of 2200 m/s |
| `Isotopes_null` | The default, a placeholder. Replace it. |

`fissileAmount` stops a run without fissile atoms with a message. `Initial_FissionProducts` calculates amounts at equilibrium for a given flux and holds the isotopes in `i_noGen`, such as the fuel, at your values. It is under construction and may change. `Initial_FissionProducts_Test` shows a call of it.

## Equations

### Power

The balances of power, precursors and decay heat groups are those of the [point kinetics](../PointKinetics_L1_powerBased.html). The isotopes add their full reactivity, not the change since the start. With flowing fuel, the energy per fission neutron $w_f/\bar\nu$ in these balances follows from the atoms in each volume and contains the energy $w_c$ below. The weight of a neutron (`SF_importance`) is taken over the mean worth of the fission neutrons, with the number of neutrons that each volume produces.

### Neutron flux

$$\phi = \frac{Q}{\sum_f w_f \sigma_{F,f} N_f + \sum_j w_{c,j} \sigma_{A,j} N_j}$$

$Q$ is the fission power, with the energy of absorbed neutrons. The sum over $f$ takes the fissile isotopes (`actinideIndex`) with their atoms $N_f$, fission cross-section $\sigma_F$ (`sigmasF`) and energy per fission $w_f$ (`w_f`). The energy $w_c$ (`w_c`) is released for each neutron absorbed in any isotope, also for one that causes a fission. With flowing fuel, each volume takes its own atoms and its share `SF_Q_fission` of $Q$. The shares must add up to 1, or a warning appears.

### Isotopes

$$\frac{d N_j}{d t} = \sum_k (a \lambda)_{jk} N_k + \phi \sum_k (y \sigma)_{jk} N_k - (\lambda_j + \sigma_{A,j} \phi)\, N_j$$

The first sum is the decay of parents and the second the production by neutrons, fission included. $\sigma_A$ (`sigmasA`) is the whole absorption, for U-235 fission and capture.

### Reactivity

$$\rho_j = -\frac{\sigma_{A,j} N_j}{\bar\nu \sum_f \sigma_{F,f} N_f}$$

$\bar\nu$ (`nus`) is the number of neutrons per fission. The isotopes in `actinideIndex` add no reactivity. With flowing fuel, each volume counts with its share of the fission neutrons and, if you set `SF_importance`, with the worth of a neutron there.

## Assumptions and limits

- **Burnup and reactivity.** The amount of fuel changes the flux and the reactivity of the absorbers, but not `rho` directly. Give the loss of reactivity through `rho_input`.
- **One spectrum.** All cross-sections in a list must belong to the same neutrons. Those of `Isotopes_TeIXeU` are for 2200 m/s; averages of a real core are usually lower.
- **One value of `nus`** holds for all fissile isotopes.
- **No fissile atoms.** At the start, or when the fuel is used up, the flux is undefined and the run stops with a message. With flowing fuel this holds for every volume.

## Use

### Fuel that stays in place

- Set the atoms of all isotopes in `mCs_start` of the isotope model. Atoms are the mass over the molar mass, times the Avogadro constant.
- Set `traceDynamics = FixedInitial` in the isotope model. It does not follow `energyDynamics` of the kinetics.
- To keep the fuel constant, set `use_noGen = true`. With `traceDynamics = SteadyStateInitial` the other isotopes then start at equilibrium. Without constant fuel there is no steady state.
- Isotopes count from the start in full. For a steady start give a `rho_input` that offsets them, or set `toggle_Reactivity = false`. Set `energyDynamics = FixedInitial` to start at `Q_fission_start`. External absorbers (`mCs_ext`) count in both cases.
- The decay heat of `Isotopes_withDecayHeat_sparseMatrix` is not in `Q_total`. Add `reactivity.Q_near` and `reactivity.Q_far` where they are absorbed, leave this energy out of `w_f` of the data, and leave `Data_DH` at its default.

### Fuel that flows

- Add `mC_gens_all` to the volumes of the core. It already contains the decay. Volumes outside the core need the decay from you.
- `mCs_all` and `mC_gens_all` hold the precursors first and then the isotopes. Give the medium the same order. The amounts are atoms of all parallel channels together.
- The atoms of the fuel come from the start values of the fluid volumes.
- `includeDH = true` adds the near part of the decay heat to `Qs`. It needs `Isotopes_external_withDecayHeat_sparseMatrix`. Add `reactivity.Qs_far` where the gamma rays are absorbed.

### Your own list

Extend `PartialIsotopes`. For every isotope the list names the number of parents, and after that their places in the list. This is the chain of `Isotopes_TeIXeU`, with 1 = Te-135, 2 = I-135, 3 = Xe-135 and 4 = U-235:

| Array | Value | Meaning |
| --- | --- | --- |
| `l_lambdas_count` | {0, 1, 1, 0} | Parents that decay to Te, I, Xe, U |
| `l_lambdas_col` | {1, 2} | I comes from 1, Xe from 2 |
| `l_lambdas` | {λ of Te, λ of I} | Decay constant times atoms per decay |
| `f_sigmasA_count` | {1, 0, 1, 0} | Sources by neutrons of Te, I, Xe, U |
| `f_sigmasA_col` | {4, 4} | Both come from 4, the U-235 |
| `f_sigmasA` | {0.061 σ, 0.003 σ} | Yield times fission cross-section |

Nothing checks the values. A wrong place in the list gives a wrong chain without a message.

## Example

A reactor of 10 MW with 5 kg of U-235 runs for 30 days. Copy the model into a new file and run it.

{{code sparse-kinetics.mo}}

It uses 0.369 kg of U-235, and the flux rises from 4.15 to 4.48·10¹⁷ 1/(m²·s). Xenon takes 2229 pcm at the end. By hand: 8.09·10²³ fissions, times 686.8/587.3 atoms lost per fission, are 9.46·10²³ atoms or 0.369 kg. The equilibrium of xenon at the last flux is $-\frac{0.064}{2.43} \cdot \frac{11.64}{11.64 + 2.12} = -0.0223$, with $\sigma \phi$ and $\lambda$ in units of 10⁻⁵ 1/s.

## Implementation

- **Size.** The number of terms grows with the number of reactions, not with the square of the number of isotopes.
- **Scaling.** The states are the amounts divided by `C_nominal` of the data.
- **Energy per neutron.** In the model for flowing fuel, the energy per fission neutron changes with the amounts of the isotopes. Its rate of change is left out of the balance of the power.
