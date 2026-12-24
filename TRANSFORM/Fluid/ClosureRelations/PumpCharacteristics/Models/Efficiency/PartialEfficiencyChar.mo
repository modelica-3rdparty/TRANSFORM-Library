within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency;
partial model PartialEfficiencyChar
  "Base model for pump efficiency characteristics"
  extends PartialCharacteristic;
  SI.Efficiency eta "Efficiency";
equation
  affinityLaw = 1.0;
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
<p>Base of the efficiency curves of <code>Pump</code> and <code>Pump_wShaft</code>: the efficiency of one pump from its volume flow rate, speed and impeller diameter. The efficiency is not scaled: <code>affinityLaw</code> is 1.</p>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>eta</code>. If its curve holds for <code>N_nominal</code> and <code>diameter_nominal</code>, it scales the volume flow rate itself; <code>n_D</code> is the exponent for the diameter.</li>
<li>Give a value above zero at every flow the pump can reach: the pump divides its hydraulic power by <code>eta</code> and stops with a message otherwise.</li>
</ul>
</html>"));
end PartialEfficiencyChar;
