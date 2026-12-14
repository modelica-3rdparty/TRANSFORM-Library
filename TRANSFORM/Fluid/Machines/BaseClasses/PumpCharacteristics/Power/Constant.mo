within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power;
model Constant "Constant | W_constant at any flow and speed"
  extends PartialPowerChar;

   parameter SI.Power W_constant = 0.0 "Shaft power of one pump" annotation(Dialog);

equation
  W =  W_constant;

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Constant;
