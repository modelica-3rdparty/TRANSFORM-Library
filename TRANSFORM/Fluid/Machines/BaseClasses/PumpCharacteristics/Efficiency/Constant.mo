within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency;
model Constant "Constant | eta_constant at any flow and speed"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.PartialEfficiencyChar;

  parameter SI.Efficiency eta_constant=1.0 "Constant efficiency"
    annotation (Dialog);

equation
  assert(eta_constant <= 1, "The efficiency eta_constant = " + String(eta_constant) + " is above 1.",
    AssertionLevel.warning);
  eta =  eta_constant;

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The efficiency <code>eta_constant</code> at any flow, speed and impeller diameter. For <code>Pump_Controlled</code> and <code>Pump_Mechanical</code>; <code>Pump</code> and <code>Pump_wShaft</code> take theirs from <code>ClosureRelations.PumpCharacteristics.Models</code>.</p>
<h4>Use</h4>
<ul>
<li>The default is 1, a pump without losses.</li>
<li>The efficiency is the ideal over the actual enthalpy rise, so the shaft power is zero at zero flow, where a real pump still takes power. If that matters, use a power curve (<code>use_powerCharacteristic = true</code>).</li>
</ul>
</html>"));
end Constant;
