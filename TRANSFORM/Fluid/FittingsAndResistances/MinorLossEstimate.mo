within TRANSFORM.Fluid.FittingsAndResistances;
model MinorLossEstimate "Minor loss calculator without fluid ports"

  input SItf.NonDim K "Minor loss coefficient"
    annotation (Dialog(group="Inputs"));
  input SI.Density rho "Density" annotation (Dialog(group="Inputs"));
  input SI.Velocity v "Velocity" annotation (Dialog(group="Inputs"));

  SI.PressureDifference dp "Pressure loss";

equation

  dp = 0.5*K*rho*v*v;

  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/minorloss.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pressure loss of a fitting from its loss coefficient, for a hand estimate next to a model: it has no ports and takes the density and the velocity as numbers. A fitting in a flow path is a class with ports, such as <code>Elbow</code> or <code>NominalLoss</code>.</p>
<h4>Equations</h4>
<pre>dp = 0.5*K*rho*v^2</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>dp</code> has the same sign in both directions of <code>v</code>.</li>
<li><code>K</code> belongs to the flow area at which <code>v</code> is taken.</li>
</ul>
</html>"));
end MinorLossEstimate;
