within TRANSFORM.Utilities.CharacteristicNumbers.Models;
model DiffusiveHeatTimeConstant "Time constant of heat conduction over a distance, as a model"
  parameter Boolean use_alpha_d = false "= true to set alpha_d, false to set d, cp and lambda";
  input SI.Length L "Distance to penetrate" annotation(Dialog(group="Inputs"));
  input SI.Density d "Density" annotation(Dialog(group="Inputs",enable = not use_alpha_d));
  input SI.SpecificHeatCapacity cp "Specific heat capacity" annotation(Dialog(group="Inputs",enable = not use_alpha_d));
  input SI.ThermalConductivity lambda "Thermal conductivity" annotation(Dialog(group="Inputs",enable = not use_alpha_d));
  input SI.ThermalDiffusivity alpha_d = lambda/(d*cp) "Thermal diffusivity" annotation(Dialog(group="Inputs",enable = use_alpha_d));
  SI.Time tau "Diffusive heat transfer time constant";
  Modelica.Blocks.Interfaces.RealOutput y "Time constant as an output signal" annotation (Placement(
        transformation(extent={{100,-10},{120,10}})));
algorithm
  tau := 0.25*L^2/alpha_d;
  y:=tau;
  annotation (defaultComponentName="tau_diff",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{-80,92},{200,52}},
          textString="%name",
          textColor={0,0,255}),
        Rectangle(
          extent={{20,40},{100,-40}},
          lineColor={0,0,0},
          fillColor={215,215,215},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{20,26},{100,-24}},
          textColor={0,0,0},
          textString="tau")}),                       Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Approximate time for a change in temperature to penetrate the distance <code>L</code> by conduction, <code>tau = L^2/(4*alpha_d)</code>. In a much shorter time a body of this thickness is not affected at the far side.</p>
<h4>Equations</h4>
<pre>alpha_d = lambda/(d*cp)</pre>
<h4>Use</h4>
<ul>
<li>With <code>use_alpha_d = true</code> set <code>alpha_d</code>. The inputs <code>d</code>, <code>cp</code> and <code>lambda</code> still need a value, which is not used.</li>
</ul>
</html>"));
end DiffusiveHeatTimeConstant;
