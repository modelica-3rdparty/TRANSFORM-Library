within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D;
model Shs "User specified | Sherwood number Sh"
  import TRANSFORM.Math.fillArray_1D;
  extends PartialSinglePhase;
  input SItf.SherwoodNumber Sh0[Medium.nC]=fill(7.54,Medium.nC) "Sherwood number"
    annotation (Dialog(group="Inputs"));
  input SItf.SherwoodNumber Shs0[nMT,Medium.nC]=fillArray_1D(Sh0,nMT)  "Sherwood number per segment, if non-uniform"
    annotation (Dialog(group="Inputs"));
  parameter Boolean use_DefaultDimension=true
    "= true to use the geometry's dimension, false dimensions0"
    annotation (Dialog(group="Inputs"));
  input SI.Length dimension0=0 "Characteristic dimension" annotation (Dialog(
        group="Inputs", enable=not use_DefaultDimension));
  input SI.Length dimensions0[nMT]=fill(dimension0,nMT)
    "Characteristic dimension per segment, if non-uniform" annotation (Dialog(group="Inputs",
        enable=not use_DefaultDimension));
  SI.Length[nMT] L_char "Characteristic length";
equation
  if use_DefaultDimension then
    L_char = dimensions;
  else
    L_char = dimensions0;
  end if;
  for i in 1:nMT loop
  Shs[i,:] = Shs0[i,:];
  alphasM[i,:] =Shs[i, :] .*diffusionCoeff[i].D_abs ./ L_char[i];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Shs;
