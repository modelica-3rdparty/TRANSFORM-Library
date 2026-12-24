within TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D;
model VolumetricTraceGeneration "User specified | Trace substance generation per unit volume"
  import TRANSFORM.Math.fillArray_1D;
  extends PartialInternalTraceGeneration;
  input SItf.ExtraPropertyFlowRatePerVolume mC_ppp[Medium.nC]=zeros(Medium.nC) "Volumetric trace substance generation rate"  annotation(Dialog(group=
          "Inputs"));
  input SItf.ExtraPropertyFlowRatePerVolume mC_ppps[nV,Medium.nC]=fillArray_1D(mC_ppp, nV)
    "Volumetric generation rate in each volume, if non-uniform"
    annotation (Dialog(group="Inputs"));
equation
  for ic in 1:Medium.nC loop
    for i in 1:nV loop
      mC_flows[i, ic] = mC_ppps[i, ic]*Vs[i];
  end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Trace substances released into the fluid in each volume of a pipe, given per unit volume of fluid. The total does not depend on how the pipe is divided. A negative rate removes a substance.</p>
<h4>Equations</h4>
<pre>mC_flows = mC_ppps*Vs</pre>
<h4>Use</h4>
<ul>
<li><code>mC_ppps</code> gives each volume its own values, one for each trace substance.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end VolumetricTraceGeneration;
