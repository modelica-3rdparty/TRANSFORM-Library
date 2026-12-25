within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
partial model PartialDistributedVolume
  "Base class for distributed 1-D volume models"
  import Modelica.Fluid.Types.Dynamics;
  replaceable package Material =
    TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Material properties" annotation (choicesAllMatching=true);
  parameter Integer nVs[1](each min=1) = {1} "# of discrete volumes";
  // Inputs provided to the volume model
  input SI.Volume Vs[nVs[1]](each min=0) "Discretized volumes"
    annotation (Dialog(group="Inputs"));
  // Initialization
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  parameter SI.Temperature Ts_start[nVs[1]]=fill(Material.T_reference, nVs[1])
    "Start temperature of each volume"
    annotation (Dialog(tab="Initialization", group="Start Value: Temperature"));
  // The mass must not depend on a start value: the density is that of Material.T_reference.
  parameter SI.Density ds_reference[nVs[1]]=fill(
      Material.density(Material.setState_T(Material.T_reference)),
      nVs[1])
    "Density of the solid at the size its geometry gives, which sets the volume masses ms"
    annotation (Dialog(tab="Advanced"));
  Material.BaseProperties materials[nVs[1]](T(each stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer),
        start=Ts_start)) "Material properties of each volume";
  // Total quantities
  final parameter SI.Mass ms[nVs[1]](each fixed=false)
    "Mass, that of the size at the start";
  SI.Mass delta_ms[nVs[1]](each min=-Modelica.Constants.inf) "Mass ms minus mass of the current volume at the current density";
  SI.InternalEnergy Us[nVs[1]] "Internal energy";
  // Energy Balance
  SI.HeatFlowRate Ubs[nVs[1]]
    "Net energy flow rates into volumes";
initial equation
  ms = Vs .* ds_reference;
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(Us) = zeros(nVs[1]);
  elseif energyDynamics == Dynamics.FixedInitial then
    materials.T = Ts_start;
  end if;
equation
  // Total Quantities
  for i in 1:nVs[1] loop
    delta_ms[i] = ms[i] - Vs[i]*materials[i].d;
    Us[i] = ms[i]*materials[i].u;
  end for;
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState then
    for i in 1:nVs[1] loop
      0 = Ubs[i];
    end for;
  else
    for i in 1:nVs[1] loop
      der(Us[i]) = Ubs[i];
    end for;
  end if;
  annotation (Documentation(info="<html>
<p>Energy balance of the volumes of <code>Conduction_1D</code>. An extending class sets <code>Vs</code> and gives the equation for <code>Ubs</code>, the sum of all energy flow rates into each volume: conduction, internal heat generation, external heat transfer and, for a moving solid, enthalpy.</p>
<p>The mass of a volume is fixed: <code>ms = Vs*ds_reference</code>, with the size at the start of the run. The stored energy is <code>Us = ms*u</code>.</p>
</html>"));
end PartialDistributedVolume;
