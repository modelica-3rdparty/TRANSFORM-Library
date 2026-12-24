within TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D;
model GenericHeatGeneration "User specified | Heat generation in each volume"
  extends PartialInternalHeatGeneration;
  input SI.HeatFlowRate Q_gen = 0 "Heat generated in each volume, all parallel pipes together" annotation(Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gens[nV]=fill(Q_gen, nV)
    "Heat generated in each volume, if non-uniform"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nV loop
    Q_flows[i] = Q_gens[i];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat generated in the fluid in each volume of a pipe, given in W. <code>VolumetricHeatGeneration</code> takes the heat per unit volume of fluid.</p>
<h4>Use</h4>
<ul>
<li><code>Q_gen</code> is the heat of one volume: the pipe gets <code>Q_gen</code> times the number of volumes, so its total changes with the number of volumes. <code>Q_gens</code> gives each volume its own value.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end GenericHeatGeneration;
