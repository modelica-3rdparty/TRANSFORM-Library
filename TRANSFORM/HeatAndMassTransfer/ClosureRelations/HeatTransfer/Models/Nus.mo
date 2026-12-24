within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models;
model Nus "User specified | Nusselt number Nu"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.PartialSinglePhase;
  input SI.NusseltNumber Nu0=7.54 "Nusselt number"
    annotation (Dialog(group="Inputs"));
  input SI.NusseltNumber Nus0[nHT]=fill(Nu0, nHT) "Nusselt number per segment, if non-uniform"
    annotation (Dialog(group="Inputs"));
  parameter Boolean use_DefaultDimension=true
    "= true to use the geometry's dimension, false dimensions0"
    annotation (Dialog(group="Inputs"));
  input SI.Length dimension0=0 "Characteristic dimension" annotation (Dialog(
        group="Inputs", enable=not use_DefaultDimension));
  input SI.Length dimensions0[nHT]=fill(dimension0, nHT)
    "Characteristic dimension per segment, if non-uniform" annotation (Dialog(group="Inputs",
        enable=not use_DefaultDimension));
  parameter Boolean use_LambdaState=true
    "= true to use the conductivity of the fluid film, false lambdas0"
    annotation (Dialog(group="Inputs"));
  parameter SI.ThermalConductivity lambda0=0 "Thermal conductivity"
    annotation (Dialog(group="Inputs", enable=not use_LambdaState));
  input SI.ThermalConductivity lambdas0[nHT]=fill(lambda0, nHT)
    "Thermal conductivity per segment, if non-uniform"
    annotation (Dialog(group="Inputs", enable=not use_LambdaState));
  SI.Length[nHT] L_char "Characteristic length";
  SI.ThermalConductivity[nHT] lambdas "Thermal conductivity";
equation
  if use_DefaultDimension then
    L_char = dimensions;
  else
    L_char = dimensions0;
  end if;
  if use_LambdaState then
    lambdas =mediums_film.lambda;
  else
    lambdas = lambdas0;
  end if;
  Nus = Nus0;
  alphas = Nus.*lambdas./L_char;
  annotation (
    defaultComponentName="heatTransfer",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer coefficient from a Nusselt number given by the user, one for all segments or one for each.</p>
<h4>Equations</h4>
<pre>
alpha = Nu*lambda/L
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The Nusselt number does not change with the flow. A constant value fits developed laminar flow, where it depends on the shape of the channel.</li>
<li>With a two-phase medium, <code>lambda</code> stays that of the phase of the fluid when the film temperature, the mean of wall and fluid, passes saturation. The limits near the critical pressure are on the page of <code>PartialHeatTransfer</code>.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The length <code>L</code> has to be the one the Nusselt number was defined with. It is the dimension of the geometry, for a channel its hydraulic diameter, unless <code>use_DefaultDimension = false</code>.</li>
<li><code>lambda</code> is the conductivity of the fluid at the film temperature, unless <code>use_LambdaState = false</code>.</li>
</ul>
</html>"));
end Nus;
