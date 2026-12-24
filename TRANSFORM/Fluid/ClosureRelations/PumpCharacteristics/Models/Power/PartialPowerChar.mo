within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power;
partial model PartialPowerChar
  "Base model for pump power characteristics"
  extends PartialCharacteristic;
  parameter SI.Power W_nominal "Nominal hydraulic power" annotation (Dialog(
        tab="Internal Interface", group="Nominal Operating Parameters"));
  parameter SI.Density d_nominal=Medium.density_phX(
      Medium.p_default,
      Medium.h_default,
      Medium.X_default) "Nominal density" annotation (Dialog(
        tab="Internal Interface", group="Nominal Operating Parameters"));
  input SI.MassFlowRate m_flow "Mass flow rate of one pump";
  SI.Power W "Shaft power of one pump";
equation
    affinityLaw = (N/N_nominal)^3*(diameter/diameter_nominal)^(n_D + 2);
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
<p>Base of the power curves of <code>Pump</code> and <code>Pump_wShaft</code>: the shaft power of one pump from its volume flow rate, speed and impeller diameter.</p>
<h4>Equations</h4>
<pre>affinityLaw = (N/N_nominal)^3*(diameter/diameter_nominal)^(n_D + 2)</pre>
<p><code>n_D</code> is 3 for a similar pump and 1 for a trimmed impeller (<code>impellerScaling</code>).</p>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>W</code> and has to use three things itself: <code>affinityLaw</code> as a factor on the power of the curve, the scaling of the volume flow rate with speed and diameter, and the density. The power of a pump is in proportion to the density of the fluid, which <code>affinityLaw</code> leaves out; <code>d_nominal</code> is the density for which the curve holds.</li>
</ul>
</html>"));
end PartialPowerChar;
