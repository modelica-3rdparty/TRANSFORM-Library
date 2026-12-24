within TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Models;
model Shs "User specified | Sherwood number Sh"
  import TRANSFORM.Math.fillArray_1D;
  extends PartialSinglePhase;
  input SItf.SherwoodNumber Sh0[nC]=fill(7.54,nC) "Sherwood number"
    annotation (Dialog(group="Inputs"));
  input SItf.SherwoodNumber Shs0[nMT,nC]=fillArray_1D(Sh0, nMT)
    "Sherwood number per segment, if non-uniform" annotation (Dialog(group="Inputs"));
  parameter Boolean use_DefaultDimension=true
    "= true to use the geometry's dimension, false dimensions0"
    annotation (Dialog(group="Inputs"));
  input SI.Length dimension0=0 "Characteristic dimension" annotation (Dialog(
        group="Inputs", enable=not use_DefaultDimension));
  input SI.Length dimensions0[nMT]=fill(dimension0, nMT)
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
  alphasM[i,:] =Shs[i, :] .* Ds_ab[i, :] ./ L_char[i];
  end for;
  annotation (
    defaultComponentName="heatTransfer",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Mass transfer coefficients from Sherwood numbers given by the user for each substance, the same for all segments or one set for each.</p>
<h4>Equations</h4>
<pre>
alphaM = Sh*D_ab/L
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The Sherwood numbers do not change with the flow. A constant value fits developed laminar flow, where it depends on the shape of the channel.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Set the diffusion coefficients of the substances in the fluid, <code>Ds_ab</code> [m2/s], in the redeclaration: the medium does not provide them.</li>
<li>The length <code>L</code> has to be the one the Sherwood number was defined with. It is the dimension of the geometry, for a channel its hydraulic diameter, unless <code>use_DefaultDimension = false</code>.</li>
</ul>
</html>"));
end Shs;
