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
  final parameter SI.Mass m(fixed=false) "Mass, that of d and V at the start";
  SI.InternalEnergy U "m*cp*(T - T_reference): the internal energy if cp is constant, not if it depends on T";
  // Energy Balance
  SI.HeatFlowRate Ub
    "Net heat flow rate into the volume";
initial equation
  m = d*V;
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(T) = 0;
  elseif energyDynamics == Dynamics.FixedInitial then
    T = T_start;
  end if;
equation
  // Total Quantities
  U = m*cp*(T - T_reference);
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState then
    0 = Ub;
  else
    // Not der(U): where cp depends on T, U is not the stored energy.
    m*cp*der(T) = Ub;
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
<pre>m = d*V      at the start of the run, then fixed
m*cp*der(T) = Ub
U = m*cp*(T - T_reference)</pre>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>V</code> and <code>Ub</code>, the sum of the heat flow rates of its ports and of the heat generated inside, and joins its ports to <code>T</code>.</li>
<li>The mass is fixed: <code>d*V</code> at the start of the run. Give <code>d</code> as the density at the size that <code>V</code> gives, not as an expression of the temperature. A <code>d</code> or <code>V</code> that changes during the run neither adds nor removes material.</li>
<li><code>cp</code> may be an expression of <code>T</code>: the heat capacity of the volume is <code>m*cp</code> at each moment. <code>U = m*cp*(T - T_reference)</code> is then not the stored energy, whose changes are the integral of <code>Ub</code>.</li>
</ul>
</html>"));
end PartialVolume_noMedia;
