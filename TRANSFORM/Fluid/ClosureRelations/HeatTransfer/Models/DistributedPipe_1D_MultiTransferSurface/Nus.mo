within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Nus "User specified | Nusselt number Nu"
  extends PartialSinglePhase;
  input SI.NusseltNumber Nu0=7.54 "Nusselt number"
    annotation (Dialog(group="Inputs"));
  input SI.NusseltNumber Nus0[nHT,nSurfaces]=fill(
      Nu0,
      nHT,
      nSurfaces) "Nusselt number per segment and surface, if non-uniform"
    annotation (Dialog(group="Inputs"));
  parameter Boolean use_DefaultDimension=true
    "= true to use the geometry's dimension, false dimensions0"
    annotation (Dialog(group="Inputs"));
  input SI.Length dimension0=0 "Characteristic dimension" annotation (Dialog(
        group="Inputs", enable=not use_DefaultDimension));
  input SI.Length dimensions0[nHT,nSurfaces]=fill(
      dimension0,
      nHT,
      nSurfaces) "Characteristic dimension per segment and surface, if non-uniform" annotation (Dialog(group=
          "Inputs", enable=not use_DefaultDimension));
  parameter Boolean use_LambdaState=true
    "= true to use the conductivity of the fluid, false lambdas0"
    annotation (Dialog(group="Inputs"));
  parameter SI.ThermalConductivity lambda0=0 "Thermal conductivity"
    annotation (Dialog(group="Inputs", enable=not use_LambdaState));
  input SI.ThermalConductivity lambdas0[nHT,nSurfaces]=fill(
      lambda0,
      nHT,
      nSurfaces) "Thermal conductivity per segment and surface, if non-uniform"
    annotation (Dialog(group="Inputs", enable=not use_LambdaState));
  SI.Length[nHT,nSurfaces] L_char "Characteristic length";
  SI.ThermalConductivity[nHT,nSurfaces] lambdas "Thermal conductivity";
equation
  if use_DefaultDimension then
    for i in 1:nHT loop
      for j in 1:nSurfaces loop
        L_char[i, j] = dimensions[i];
      end for;
    end for;
  else
    L_char = dimensions0;
  end if;
  if use_LambdaState then
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
    lambdas[i,j] =mediaProps[i].lambda;
      end for;
    end for;
  else
    lambdas = lambdas0;
  end if;
  Nus = Nus0;
  alphas = Nus .* lambdas ./ L_char;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer with a Nusselt number that you give, one for all or one for each segment and surface. It does not depend on the flow.</p>
<h4>Equations</h4>
<pre>alphas = Nus*lambdas/L_char</pre>
<h4>Use</h4>
<ul>
<li>The default 7.54 is for developed laminar flow between wide parallel plates of one temperature. For a round tube, developed laminar flow has 3.66 at a uniform wall temperature and 4.36 at a uniform heat flux.</li>
<li>With <code>use_DefaultDimension = false</code> set <code>dimension0</code>, and with <code>use_LambdaState = false</code> set <code>lambda0</code>: both are zero by default.</li>
</ul>
</html>"));
end Nus;
