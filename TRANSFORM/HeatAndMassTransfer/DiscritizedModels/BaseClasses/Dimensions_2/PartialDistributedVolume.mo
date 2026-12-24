within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2;
partial model PartialDistributedVolume
  "Base class for distributed 2-D volume models"
  import Modelica.Fluid.Types.Dynamics;
  replaceable package Material =
    TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Material properties" annotation (choicesAllMatching=true);
  parameter Integer nVs[2](each min=1) = {1,1} "# of discrete volumes";
  // Inputs provided to the volume model
  input SI.Volume Vs[nVs[1],nVs[2]](each min=0) "Discretized volumes"
    annotation (Dialog(group="Inputs"));
  // Initialization
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  parameter SI.Temperature Ts_start[nVs[1],nVs[2]]=fill(
      Material.T_reference,
      nVs[1],
      nVs[2]) "Start temperature of each volume"
    annotation (Dialog(tab="Initialization", group="Start Value: Temperature"));
  // The mass must not depend on a start value: the density is that of Material.T_reference.
  parameter SI.Density ds_reference[nVs[1],nVs[2]]=fill(
      Material.density(Material.setState_T(Material.T_reference)),
      nVs[1],
      nVs[2])
    "Density of the solid at the size its geometry gives, which sets the volume masses ms"
    annotation (Dialog(tab="Advanced"));
  Material.BaseProperties materials[nVs[1],nVs[2]](T(each stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer), start=Ts_start)) "Material properties of each volume";
  // Total quantities
  final parameter SI.Mass ms[nVs[1],nVs[2]](each fixed=false)
    "Mass, that of the size at the start";
  SI.Mass delta_ms[nVs[1],nVs[2]](each min=-Modelica.Constants.inf) "Mass ms minus mass of the current volume at the current density";
  SI.InternalEnergy Us[nVs[1],nVs[2]] "Internal energy";
  // Energy Balance
  SI.HeatFlowRate Ubs[nVs[1],nVs[2]]
    "Net energy flow rates into volumes";
initial equation
  ms = Vs .* ds_reference;
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(Us) = zeros(nVs[1], nVs[2]);
  elseif energyDynamics == Dynamics.FixedInitial then
    materials.T = Ts_start;
  end if;
equation
  // Total Quantities
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      delta_ms[i, j] = ms[i, j] - Vs[i, j]*materials[i, j].d;
      Us[i, j] = ms[i, j]*materials[i, j].u;
    end for;
  end for;
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState then
    for i in 1:nVs[1] loop
      for j in 1:nVs[2] loop
        0 = Ubs[i, j];
      end for;
    end for;
  else
    for i in 1:nVs[1] loop
      for j in 1:nVs[2] loop
        der(Us[i, j]) = Ubs[i, j];
      end for;
    end for;
  end if;
  annotation (Documentation(info="<html>
<p>Energy balance of the volumes of <code>Conduction_2D</code>. An extending class sets <code>Vs</code> and gives the equation for <code>Ubs</code>, the sum of the energy flow rates into each volume from conduction, internal heat generation and external heat transfer.</p>
<p>The mass of a volume is fixed: <code>ms = Vs*ds_reference</code>, with the size at the start of the run. The stored energy is <code>Us = ms*u</code>.</p>
</html>"));
end PartialDistributedVolume;
