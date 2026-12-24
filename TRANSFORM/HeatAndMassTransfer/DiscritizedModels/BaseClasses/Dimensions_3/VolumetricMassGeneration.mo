within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model VolumetricMassGeneration "Molar generation rate per unit volume"
  import TRANSFORM.Math.fillArray_3D;
  extends PartialInternalMassGeneration;
  input SItf.MolarRxnRatePerVolume n_ppp[nC] = zeros(nC) "Molar generation rate per unit volume in every volume" annotation(Dialog(group="Inputs"));
  input SItf.MolarRxnRatePerVolume n_ppps[nVs[1],nVs[2],nVs[3],nC] = fillArray_3D(n_ppp,nVs[1],nVs[2],nVs[3]) "Molar generation rate per unit volume, if not uniform" annotation(Dialog(group="Inputs"));
equation
  for ic in 1:nC loop
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for k in 1:nVs[3] loop
        n_flows[i, j, k, ic] = n_ppps[i, j, k, ic]*Vs[i, j, k];
      end for;
    end for;
  end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Trace substances released in each volume of <code>HMTransfer_3D</code>, given for each substance as a rate per unit volume of the solid. A negative rate removes a substance.</p>
<h4>Equations</h4>
<p>With <code>n_ppp</code> in mol/(m3.s):</p>
<pre>
n_flow = n_ppp*V
</pre>
<h4>Use</h4>
<ul>
<li><code>n_ppps</code> gives each volume its own values.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end VolumetricMassGeneration;
