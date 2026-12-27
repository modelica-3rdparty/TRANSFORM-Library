within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals;
partial model PartialInternal "Base vessel model with liquid level and internals"
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.GenericVolume(V_displaced=V_internals);
  extends PartialWithInternals;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the vessels with a liquid level and with internals such as tubes: <code>TwoVolume_withLevel.GenericVolume</code> together with the transfer areas of <code>PartialWithInternals</code>. The condensers accept any geometry that extends it.</p>
</html>"));
end PartialInternal;
