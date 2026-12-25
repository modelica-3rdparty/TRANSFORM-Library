within TRANSFORM.HeatAndMassTransfer.Volumes.BaseClasses;
partial model PartialVolume "Base class for lumped solid volumes"
  import Modelica.Fluid.Types.Dynamics;
  extends TRANSFORM.Fluid.Interfaces.Records.Visualization_showName;
  replaceable package Material = TRANSFORM.Media.Solids.SS304 constrainedby TRANSFORM.Media.Interfaces.Solids.PartialAlloy
                                            "Material properties" annotation (
      choicesAllMatching=true);
  input SI.Volume V "Volume" annotation (Dialog(group="Inputs"));
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  parameter SI.Temperature T_start=298.15 "Start temperature"
    annotation (Dialog(tab="Initialization", group="Start Value: Temperature"));
  // The mass must not depend on a start value: the density is that of Material.T_reference.
  parameter SI.Density d_reference=Material.density(Material.setState_T(Material.T_reference))
    "Density of the solid at the size V gives, which sets the mass m"
    annotation (Dialog(tab="Advanced"));
  Material.BaseProperties material(T(stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer), start=
          T_start)) "Material properties of the volume";
  // Total quantities
  final parameter SI.Mass m(fixed=false) "Mass, that of V at the start";
  SI.InternalEnergy U "Internal energy";
  // Energy Balance
  SI.HeatFlowRate Ub
    "Net heat flow rate into the volume";
initial equation
  m = V*d_reference;
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(U) = 0;
    //der(T)=0;
  elseif energyDynamics == Dynamics.FixedInitial then
    material.T = T_start;
  end if;
equation
  // Total Quantities
  U = m*material.u;
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState then
    0 = Ub;
  else
    der(U) = Ub;
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{-149,112},{151,72}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName))}),               Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialVolume;
