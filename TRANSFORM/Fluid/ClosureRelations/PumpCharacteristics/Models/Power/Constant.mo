within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power;
model Constant "Constant | W_constant at any flow and speed"
  extends TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PartialPowerChar;
   parameter SI.Power W_constant = 0.0 "Shaft power of one pump" annotation(Dialog);
algorithm
  W := W_constant;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The shaft power <code>W_constant</code> of one pump at any flow, speed and impeller diameter. For <code>Pump</code> and <code>Pump_wShaft</code> with <code>use_powerCharacteristic = true</code>; <code>Pump_Controlled</code> and <code>Pump_Mechanical</code> take theirs from <code>Machines.BaseClasses.PumpCharacteristics</code>.</p>
<h4>Use</h4>
<ul>
<li>Set <code>W_constant</code>: with its default of 0 the pump raises the pressure without power.</li>
<li>The power does not fall with the speed, so a pump that slows down still takes it. Use <code>PerformanceCurve</code> for a pump whose speed changes.</li>
</ul>
</html>"));
end Constant;
