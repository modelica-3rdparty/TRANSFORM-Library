within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model TotalHeatGeneration "Total heat generation rate split equally among the volumes"
  extends PartialInternalHeatGeneration;
  input SI.HeatFlowRate Q_gen = 0 "Heat generation rate of all volumes and parallel components together" annotation(Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gens[nVs[1]] = fill(Q_gen/nVs[1],nVs[1]) "Heat generation rate in each volume, all parallel components, if not equal" annotation(Dialog(group="Inputs"));
equation
  for i in 1:nVs[1] loop
    Q_flows[i] = Q_gens[i];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat generated in <code>Conduction_1D</code>, given as the total of the body and split equally among its volumes: each gets <code>Q_gen/nVs[1]</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Every volume gets the same heat, whatever its size. Where the volumes differ in size, as in a cylinder divided along its radius, the heat per unit volume is therefore not uniform; use <code>VolumetricHeatGeneration</code> for that.</li>
</ul>
<h4>Use</h4>
<ul>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end TotalHeatGeneration;
