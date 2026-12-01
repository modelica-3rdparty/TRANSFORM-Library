within TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D;
model None "No conduction"
  extends PartialFluidConduction;
equation
  Q_flows = zeros(nV - 1);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>No heat conduction in the fluid from one volume to the next (default).</p>
</html>"));
end None;
