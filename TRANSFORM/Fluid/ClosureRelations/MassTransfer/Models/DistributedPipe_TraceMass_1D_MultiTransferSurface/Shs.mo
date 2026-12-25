within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface;
model Shs "User specified | Sherwood number Sh"
  import TRANSFORM.Math.fillArray_2D;
  extends PartialSinglePhase;
  input SItf.SherwoodNumber Sh0[nC]=fill(7.54, nC)
    "Sherwood number" annotation (Dialog(group="Inputs"));
  input SItf.SherwoodNumber Shs0[nMT,nSurfaces,nC]=fillArray_2D(
      Sh0,
      nMT,
      nSurfaces) "Sherwood number per segment and surface, if non-uniform"
    annotation (Dialog(group="Inputs"));
  parameter Boolean use_DefaultDimension=true
    "= true to use the geometry's dimension, false dimensions0"
    annotation (Dialog(group="Inputs"));
  input SI.Length dimension0=0 "Characteristic dimension" annotation (Dialog(
        group="Inputs", enable=not use_DefaultDimension));
  input SI.Length dimensions0[nMT,nSurfaces]=fill(
      dimension0,
      nMT,
      nSurfaces) "Characteristic dimension per segment and surface, if non-uniform" annotation (Dialog(group="Inputs",
        enable=not use_DefaultDimension));
  SI.Length[nMT,nSurfaces] L_char "Characteristic length";
equation
  if use_DefaultDimension then
    for i in 1:nMT loop
      for j in 1:nSurfaces loop
        L_char[i, j] = dimensions[i];
      end for;
    end for;
  else
    L_char = dimensions0;
  end if;
  for i in 1:nMT loop
    for j in 1:nSurfaces loop
      Shs[i, j, :] = Shs0[i, j, :];
      alphasM[i, j, :] = Shs[i, j, :] .* diffusionCoeff[i].D_abs ./ L_char[i, j];
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Transfer of trace substances between fluid and wall with a Sherwood number that you give, one for each substance or one for each segment, surface and substance. It does not depend on the flow.</p>
<h4>Equations</h4>
<pre>alphasM = Shs*D_abs/L_char</pre>
<h4>Use</h4>
<ul>
<li>Choose a <code>DiffusionCoeff</code>: with the default, practically nothing passes.</li>
<li>The default 7.54 is for developed laminar flow between wide parallel plates of one concentration.</li>
<li>With <code>use_DefaultDimension = false</code> set <code>dimension0</code>: it is zero by default.</li>
</ul>
</html>"));
end Shs;
