within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power;
model Constant "Constant | W_constant at any flow and speed"
  extends PartialPowerChar;

   parameter SI.Power W_constant = 0.0 "Shaft power of one pump" annotation(Dialog);

equation
  W =  W_constant;

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The shaft power <code>W_constant</code> of one pump at any flow, speed, impeller diameter and density. For <code>Pump_Controlled</code> and <code>Pump_Mechanical</code> with <code>use_powerCharacteristic = true</code>; <code>Pump</code> and <code>Pump_wShaft</code> take theirs from <code>ClosureRelations.PumpCharacteristics.Models</code>.</p>
<h4>Use</h4>
<ul>
<li>Set <code>W_constant</code>: with its default of 0 the pump raises the pressure without power.</li>
<li>The power does not fall with the speed, so a pump that slows down still takes it. Use <code>PerformanceCurve</code> for a pump whose speed changes.</li>
</ul>
</html>"));
end Constant;
