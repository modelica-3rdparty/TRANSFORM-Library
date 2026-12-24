within TRANSFORM.HeatAndMassTransfer.Volumes.BaseClasses;
partial model PartialVolume_noMedia "Base class for lumped solid volumes with properties as inputs"
  import Modelica.Fluid.Types.Dynamics;
  extends TRANSFORM.Fluid.Interfaces.Records.Visualization_showName;
  input SI.Volume V "Volume" annotation (Dialog(group="Inputs"));
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  parameter SI.Temperature T_start=298.15 "Start temperature"
    annotation (Dialog(tab="Initialization", group="Start Value: Temperature"));
  parameter SI.Temperature T_reference=273.15
    "Reference temperature for zero internal energy"
    annotation (Dialog(tab="Advanced"));
  input SI.Density d "Density" annotation (Dialog(group="Inputs"));
  input SI.SpecificHeatCapacity cp "Specific heat capacity"
    annotation (Dialog(group="Inputs"));
  SI.Temperature T(stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer), start=T_start) "Temperature";
  // Total quantities
  SI.Mass m "Mass";
  SI.InternalEnergy U "Internal energy";
  // Energy Balance
  SI.HeatFlowRate Ub
    "Net heat flow rate into the volume";
initial equation
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(U) = 0;
  elseif energyDynamics == Dynamics.FixedInitial then
    T = T_start;
  end if;
equation
  // Total Quantities
  m = d*V;
  U = m*cp*(T - T_reference);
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
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the solid volumes with one temperature whose density and heat capacity are inputs: it has the mass, the stored energy and the energy balance. <code>PartialVolume</code> takes the properties from a material package instead.</p>
<h4>Equations</h4>
<pre>m = d*V
U = m*cp*(T - T_reference)
der(U) = Ub</pre>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>V</code> and <code>Ub</code>, the sum of the heat flow rates of its ports and of the heat generated inside, and joins its ports to <code>T</code>.</li>
<li>If <code>cp</code> is an expression of <code>T</code>, the heat capacity of the volume is not <code>m*cp</code>.</li>
</ul>
</html>"));
end PartialVolume_noMedia;
