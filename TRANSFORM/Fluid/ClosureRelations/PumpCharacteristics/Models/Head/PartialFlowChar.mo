within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head;
partial model PartialFlowChar
  "Base model for pump head characteristics"
  extends PartialCharacteristic;
  input Boolean checkValve "= true to prevent reverse flow" annotation (Dialog(tab="Internal Interface",group="Inputs"));
  parameter SI.Height head_nominal "Nominal head" annotation (Dialog(tab="Internal Interface",group="Nominal Operating Parameters"));
  SI.Length head "Pump head (SI.Length, not SI.Height: Height has min = 0 and the head is negative past the end of the head curve and with flow forward through a slow pump)";
equation
  affinityLaw = (N/N_nominal)^2*(diameter/diameter_nominal)^2;
  annotation (defaultComponentName="flowCurve",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                             Ellipse(
          extent={{100,100},{-100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Text(
          extent={{-64,12},{64,-14}},
          textColor={0,0,0},
          textString="%name")}),                     Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the pump head curves: the head of one pump from its volume flow rate, speed and impeller diameter.</p>
<h4>Equations</h4>
<pre>affinityLaw = (N/N_nominal)^2*(diameter/diameter_nominal)^2</pre>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>head</code> and has to use three things itself: <code>affinityLaw</code> as a factor on the head of the curve, the scaling of the volume flow rate with speed and diameter (<code>n_D</code> is the exponent for the diameter), and <code>checkValve</code>, which closes the pump to reverse flow.</li>
</ul>
</html>"));
end PartialFlowChar;
