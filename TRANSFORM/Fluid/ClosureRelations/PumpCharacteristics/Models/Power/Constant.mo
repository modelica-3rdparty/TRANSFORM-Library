within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power;
model Constant "Constant | W_constant at any flow and speed"
  extends TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PartialPowerChar;
   parameter SI.Power W_constant = 0.0 "Shaft power of one pump" annotation(Dialog);
algorithm
  W := W_constant;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Constant;
