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
  parameter SI.Density ds_reference[nVs[1]]=Material.density(Material.setState_T(Ts_start))
    "Reference density that sets the volume masses ms"
    annotation (Dialog(tab="Advanced"));
  Material.BaseProperties materials[nVs[1]](T(each stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer),
        start=Ts_start)) "Material properties of each volume";
  // Total quantities
  SI.Mass ms[nVs[1]] "Mass";
  SI.Mass delta_ms[nVs[1]] "Mass at reference density minus mass at current density";
  SI.InternalEnergy Us[nVs[1]] "Internal energy";
  // Energy Balance
  SI.HeatFlowRate Ubs[nVs[1]]
    "Net energy flow rates into volumes";
initial equation
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(Us) = zeros(nVs[1]);
  elseif energyDynamics == Dynamics.FixedInitial then
    materials.T = Ts_start;
  end if;
equation
  // Total Quantities
  for i in 1:nVs[1] loop
    ms[i] = Vs[i]*ds_reference[i];
    delta_ms[i] = ms[i] - Vs[i]*materials[i].d;
    Us[i] = Vs[i]*materials[i].d*materials[i].u;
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
</html>"));
end PartialDistributedVolume;
