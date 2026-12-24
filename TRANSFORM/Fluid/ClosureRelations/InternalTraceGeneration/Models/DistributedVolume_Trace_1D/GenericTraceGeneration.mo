within TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D;
model GenericTraceGeneration "User specified | Trace substance generation in each volume"
  import TRANSFORM.Math.fillArray_1D;
  extends PartialInternalTraceGeneration;
  input SItf.ExtraPropertyFlowRate mC_gen[Medium.nC]=zeros(Medium.nC) "Generation rate in each volume, all parallel pipes together"  annotation(Dialog(group=
          "Inputs"));
  input SItf.ExtraPropertyFlowRate mC_gens[nV,Medium.nC]=fillArray_1D(mC_gen, nV)
    "Trace substance generated in each volume, if non-uniform"
    annotation (Dialog(group="Inputs"));
equation
  for ic in 1:Medium.nC loop
    for i in 1:nV loop
      mC_flows[i, ic] =mC_gens[i, ic];
  end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Trace substances released into the fluid in each volume of a pipe, one rate for each trace substance of the medium. A negative rate removes a substance. <code>VolumetricTraceGeneration</code> takes the rate per unit volume of fluid.</p>
<h4>Use</h4>
<ul>
<li><code>mC_gen</code> is the rate of one volume: the pipe gets <code>mC_gen</code> times the number of volumes. <code>mC_gens</code> gives each volume its own values.</li>
<li>The rate has the unit in which the substance is counted, per second: atoms/s if the trace substance is in atoms per kg of fluid, kg/s if it is in kg per kg.</li>
<li><code>UsersGuide.nParallel</code> has the rule for parallel components.</li>
</ul>
</html>"));
end GenericTraceGeneration;
