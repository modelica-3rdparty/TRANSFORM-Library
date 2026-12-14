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
        coordinateSystem(preserveAspectRatio=false)));
end VolumetricHeatGeneration;
