within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model GenericMassGeneration "Molar generation rate set for each volume"
  import TRANSFORM.Math.fillArray_3D;
  extends PartialInternalMassGeneration;
  input SI.MolarFlowRate n_gen[nC] = zeros(nC) "Molar generation rate in every volume, all parallel components" annotation(Dialog(group="Inputs"));
  input SI.MolarFlowRate n_gens[nVs[1],nVs[2],nVs[3],nC] = fillArray_3D(n_gen,nVs[1],nVs[2],nVs[3]) "Molar generation rate in each volume, all parallel components, if not uniform" annotation(Dialog(group="Inputs"));
equation
  for ic in 1:nC loop
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for k in 1:nVs[3] loop
        n_flows[i, j, k, ic] = n_gens[i, j, k, ic];
      end for;
    end for;
  end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Trace substances released in each volume of <code>HMTransfer_3D</code>, given in mol/s for each substance. <code>VolumetricMassGeneration</code> takes the rate per unit volume. A negative rate removes a substance.</p>
<h4>Use</h4>
<ul>
<li><code>n_gen</code> is the rate of one volume: the body gets <code>n_gen</code> times the number of volumes. <code>n_gens</code> gives each volume its own values.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end GenericMassGeneration;
