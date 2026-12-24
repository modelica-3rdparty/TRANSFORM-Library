within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model VolumetricHeatGeneration "Heat generation rate per unit volume"
  extends PartialInternalHeatGeneration;
  input SItf.VolumetricHeatGenerationRate q_ppp=0 "Heat generation rate per unit volume in every volume"
    annotation (Dialog(group="Inputs"));
  input SItf.VolumetricHeatGenerationRate q_ppps[nVs[1],nVs[2],nVs[3]]=fill(
      q_ppp,
      nVs[1],
      nVs[2],
      nVs[3]) "Heat generation rate per unit volume, if not uniform"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for k in 1:nVs[3] loop
        Q_flows[i, j, k] = q_ppps[i, j, k]*Vs[i, j, k];
      end for;
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat generated in each volume of <code>Conduction_3D</code>, given per unit volume of the solid. The total does not depend on how the body is divided.</p>
<h4>Equations</h4>
<pre>
Q_flow = q_ppp*V
</pre>
<h4>Use</h4>
<ul>
<li><code>q_ppps</code> gives each volume its own value: use the average of the heat generation over that volume.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end VolumetricHeatGeneration;
