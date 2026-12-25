within TRANSFORM.HeatAndMassTransfer.FinEfficiency;
model RectangleAnnular "Annular fin efficiency model"
  import TRANSFORM.Math.besselI;
  import TRANSFORM.Math.besselK;
  extends TRANSFORM.HeatAndMassTransfer.FinEfficiency.BaseClasses.PartialFinEfficiency;
  parameter Boolean use_NonDimensional = false "= true to set mr_inner and mr_outer, false to compute them";
  input SI.CoefficientOfHeatTransfer alpha "Average heat transfer coefficient" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.ThermalConductivity lambda "Thermal conductivity" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length r_inner "Fin inner radius" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length r_outer "Fin outer radius" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SI.Length th "Fin thickness" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));
  input SItf.NonDim mr_inner = sqrt(2*alpha/(lambda*th))*r_inner "Non-dimensional r_inner fin parameter" annotation(Dialog(group="Inputs",enable=use_NonDimensional));
  input SItf.NonDim mr_outer = sqrt(2*alpha/(lambda*th))*(r_outer + 0.5*th) "Non-dimensional corrected outer radius fin parameter" annotation(Dialog(group="Inputs",enable=use_NonDimensional));
  input SI.Length pitch "Distance between fin centers along the tube" annotation(Dialog(group="Inputs",enable=not use_NonDimensional));

  SI.Area surfaceArea= 2*Modelica.Constants.pi*((r_outer + 0.5*th)^2 - r_inner^2) "Fin surface area that eta refers to";
  SI.Area surfaceArea_tip = 2*Modelica.Constants.pi*r_outer*(th) "Area of the outer edge, already part of surfaceArea";
  SI.Area surfaceArea_pitch = 2*Modelica.Constants.pi*r_inner*(pitch) "Bare tube area over one pitch";
  SI.Area surfaceArea_base = 2*Modelica.Constants.pi*r_inner*(th) "Tube area under one fin";
  SI.Area surfaceArea_total = surfaceArea+surfaceArea_pitch-surfaceArea_base "Fin and open tube area over one pitch";
  SI.Efficiency eta_overall "Efficiency of fin and open tube, for surfaceArea_total";

algorithm
  // Near mr_outer = 0 the formula is 0/0: its limit, which it misses by less than 1e-7 there
  eta :=noEvent(if mr_outer > 1e-4 then 2*mr_inner/(mr_outer^2 - mr_inner^2)*(besselK(1, mr_inner)*
    besselI(1, mr_outer) - besselI(1, mr_inner)*besselK(1,
    mr_outer))/(besselI(0, mr_inner)*besselK(1, mr_outer) +
    besselK(0, mr_inner)*besselI(1, mr_outer)) else 1);
  eta_overall :=1 - surfaceArea/surfaceArea_total*(1 - eta);

  annotation (defaultComponentName="finEfficiency",Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/RectangularAnnular.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Efficiency of a flat ring of constant thickness around a tube. Heat also leaves at its outer edge: <code>eta</code> and <code>surfaceArea</code> use <code>r_outer + 0.5*th</code> to include it.</p>
<h4>Use</h4>
<ul>
<li><code>eta</code> and the output <code>y</code> belong to <code>surfaceArea</code> of one fin. <code>eta_overall</code> belongs to <code>surfaceArea_total</code>, one fin with the open tube up to the next fin. Do not mix the pairs.</li>
</ul>
</html>"));
end RectangleAnnular;
