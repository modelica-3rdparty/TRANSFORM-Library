within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model OhmicHeatGeneration "Ohmic heat generation of a current along dimension 1"
  extends PartialInternalHeatGeneration;
  input SI.Current I=0 "Current through every volume along dimension 1, all parallel components"
    annotation (Dialog(group="Inputs"));
  input SI.Current Is[nVs[1],nVs[2],nVs[3]]=fill(
      I,
      nVs[1],
      nVs[2],
      nVs[3]) "Current through each volume, all parallel components, if not uniform"
    annotation (Dialog(group="Inputs"));
  SI.Resistance R[nVs[1],nVs[2],nVs[3]] "Electrical resistance, all parallel components together";
  SI.Resistivity rho_e[nVs[1],nVs[2],nVs[3]]=Material.electricalResistivity(
      states) "Electrical resistivity";
equation
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for k in 1:nVs[3] loop
        R[i, j, k] = rho_e[i, j, k]*lengths_1[i, j, k]*2/(crossAreas_1[i, j, k]
           + crossAreas_1[i + 1, j, k]);
        Q_flows[i, j, k] = R[i, j, k]*Is[i, j, k]^2;
      end for;
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat of an electric current that flows through the volumes of <code>Conduction_3D</code> along dimension 1.</p>
<h4>Equations</h4>
<p>For a volume with the resistivity <code>rho_e</code> of the material, the length <code>dx</code> along dimension 1 and the areas <code>A_a</code> and <code>A_b</code> of its two faces across dimension 1:</p>
<pre>
R = rho_e*dx/((A_a + A_b)/2)
Q_flow = R*I^2
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The current is given, not computed: it does not move to the volumes with the lower resistance.</li>
<li>Volumes in series along dimension 1 carry the same current. Volumes side by side share it: give each its part in <code>I</code> or <code>Is</code>, not the whole current.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The material must define <code>electricalResistivity</code>; most solids in <code>Media.Solids</code> do not.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end OhmicHeatGeneration;
