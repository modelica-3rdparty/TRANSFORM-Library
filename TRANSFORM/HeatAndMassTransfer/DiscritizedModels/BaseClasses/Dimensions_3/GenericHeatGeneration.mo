within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model GenericHeatGeneration "Heat generation rate set for each volume"
  extends PartialInternalHeatGeneration;
  input SI.HeatFlowRate Q_gen=0 "Heat generation rate in every volume, all parallel components"
    annotation (Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gens[nVs[1],nVs[2],nVs[3]]=fill(
      Q_gen,
      nVs[1],
      nVs[2],
      nVs[3]) "Heat generation rate in each volume, all parallel components, if not uniform"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for k in 1:nVs[3] loop
        Q_flows[i, j, k] = Q_gens[i, j, k];
      end for;
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat generated in each volume of <code>Conduction_3D</code>, given in W. <code>TotalHeatGeneration</code> takes the heat of the whole body, <code>VolumetricHeatGeneration</code> the heat per unit volume.</p>
<h4>Use</h4>
<ul>
<li><code>Q_gen</code> is the heat of one volume: the body gets <code>Q_gen</code> times the number of volumes, so its total changes with the number of volumes. <code>Q_gens</code> gives each volume its own value.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end GenericHeatGeneration;
