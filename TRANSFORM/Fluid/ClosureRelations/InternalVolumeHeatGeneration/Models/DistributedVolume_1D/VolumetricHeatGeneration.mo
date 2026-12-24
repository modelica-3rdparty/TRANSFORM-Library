within TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D;
model VolumetricHeatGeneration "User specified | Heat generation per unit volume"
  extends PartialInternalHeatGeneration;
  input SItf.VolumetricHeatGenerationRate q_ppp = 0 "Volumetric heat generation rate" annotation(Dialog(group="Inputs"));
  input SItf.VolumetricHeatGenerationRate q_ppps[nV]=fill(q_ppp, nV)
    "Volumetric generation rate in each volume, if non-uniform"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nV loop
    Q_flows[i] = q_ppps[i]*Vs[i];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat generated in the fluid in each volume of a pipe, given per unit volume of fluid. The total does not depend on how the pipe is divided.</p>
<h4>Equations</h4>
<pre>Q_flows = q_ppps*Vs</pre>
<h4>Use</h4>
<ul>
<li><code>q_ppps</code> gives each volume its own value: use the average of the heat generation over that volume.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end VolumetricHeatGeneration;
