within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency;
model Constant "Constant | eta_constant at any flow and speed"
  extends TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.PartialEfficiencyChar;
   parameter SI.Efficiency eta_constant = 1.0 "Constant efficiency" annotation(Dialog);
equation
  assert(eta_constant <= 1, "The efficiency eta_constant = " + String(eta_constant) + " is above 1.",
    AssertionLevel.warning);
algorithm
  eta := eta_constant;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The efficiency <code>eta_constant</code> at any flow, speed and impeller diameter. For <code>Pump</code> and <code>Pump_wShaft</code>; <code>Pump_Controlled</code> and <code>Pump_Mechanical</code> take theirs from <code>Machines.BaseClasses.PumpCharacteristics</code>.</p>
<h4>Use</h4>
<ul>
<li>The default is 1, a pump without losses.</li>
<li>The shaft power of the pump is its hydraulic power divided by this efficiency, so it is zero at zero flow, where a real pump still takes power. If that matters, use a power curve (<code>use_powerCharacteristic = true</code>).</li>
</ul>
</html>"));
end Constant;
