within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
partial model PartialDistributedVolume
  "Base class for distributed 3-D volume models"
  import Modelica.Fluid.Types.Dynamics;
  replaceable package Material =
    TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Material properties" annotation (choicesAllMatching=true);
  parameter Integer nVs[3](each min=1) = {1,1,1} "# of discrete volumes";
  // Inputs provided to the volume model
  input SI.Volume Vs[nVs[1],nVs[2],nVs[3]](each min=0) "Discretized volumes"
    annotation (Dialog(group="Inputs"));
  // Initialization
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  parameter SI.Temperature Ts_start[nVs[1],nVs[2],nVs[3]]=fill(
      Material.T_reference,
      nVs[1],
      nVs[2],
      nVs[3]) "Start temperature of each volume"
    annotation (Dialog(tab="Initialization", group="Start Value: Temperature"));
  parameter SI.Density ds_reference[nVs[1],nVs[2],nVs[3]]=Material.density(Material.setState_T(Ts_start))
    "Reference density that sets the volume masses ms"
    annotation (Dialog(tab="Advanced"));
  Material.BaseProperties materials[nVs[1],nVs[2],nVs[3]](T(each stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer), start=Ts_start)) "Material properties of each volume";
  // Total quantities
  SI.Mass ms[nVs[1],nVs[2],nVs[3]] "Mass";
  SI.Mass delta_ms[nVs[1],nVs[2],nVs[3]] "Mass at reference density minus mass at current density";
  SI.InternalEnergy Us[nVs[1],nVs[2],nVs[3]] "Internal energy";
  // Energy Balance
  SI.HeatFlowRate Ubs[nVs[1],nVs[2],nVs[3]]
    "Net energy flow rates into volumes";
initial equation
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(Us) = zeros(
      nVs[1],
      nVs[2],
      nVs[3]);
  elseif energyDynamics == Dynamics.FixedInitial then
    materials.T = Ts_start;
  end if;
equation
  // Total Quantities
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for k in 1:nVs[3] loop
        ms[i, j, k] = Vs[i, j, k]*ds_reference[i, j, k];
        delta_ms[i, j, k] = ms[i, j, k] - Vs[i, j, k]*materials[i, j, k].d;
        Us[i, j, k] = Vs[i, j, k]*materials[i, j, k].d*materials[i, j, k].u;
      end for;
    end for;
  end for;
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState then
    for i in 1:nVs[1] loop
      for j in 1:nVs[2] loop
        for k in 1:nVs[3] loop
          0 = Ubs[i, j, k];
        end for;
      end for;
    end for;
  else
    for i in 1:nVs[1] loop
      for j in 1:nVs[2] loop
        for k in 1:nVs[3] loop
          der(Us[i, j, k]) = Ubs[i, j, k];
        end for;
      end for;
    end for;
  end if;
  annotation (Documentation(info="<html>
<p>Energy balance of the volumes of <code>Conduction_3D</code>. An extending class sets <code>Vs</code> and gives the equation for <code>Ubs</code>, the sum of the energy flow rates into each volume from conduction and internal heat generation.</p>
</html>"));
end PartialDistributedVolume;
