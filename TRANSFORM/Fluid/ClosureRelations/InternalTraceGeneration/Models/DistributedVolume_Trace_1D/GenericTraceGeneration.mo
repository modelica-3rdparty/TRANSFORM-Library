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
        coordinateSystem(preserveAspectRatio=false)));
end GenericTraceGeneration;
