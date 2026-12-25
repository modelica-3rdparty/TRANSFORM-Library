within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
model Circle "Circle or characteristic average dimension"
  parameter Boolean use_Dimension=true
    "= true to use dimension_avg, false crossArea_avg and perimeter_avg"
    annotation (Evaluate=true);
  input SI.Length dimension_avg=0.01
    "Characteristic dimension (e.g., hydraulic diameter)"
    annotation (Dialog(group="Inputs", enable=use_Dimension));
  input SI.Area crossArea_avg=0.25*Modelica.Constants.pi*dimension_avg*dimension_avg
    "Cross sectional area"
    annotation (Dialog(group="Inputs", enable=not use_Dimension));
  input SI.Length perimeter_avg=Modelica.Constants.pi*dimension_avg "Wetted perimeter"
    annotation (Dialog(group="Inputs", enable=not use_Dimension));
  input SItf.NonDim k_lam = 1.0 "Laminar region geometric correction coefficient" annotation (Dialog(group="Inputs"));
  input SItf.NonDim k_turb = 1.0 "Turbulent region geometric correction coefficient" annotation (Dialog(group="Inputs"));
  extends PartialGeometry(
    final dimension=if use_Dimension then dimension_avg else 4*crossArea/perimeter,
    final crossArea=if use_Dimension then 0.25*Modelica.Constants.pi*dimension*dimension else crossArea_avg,
    final perimeter=if use_Dimension then Modelica.Constants.pi*dimension else perimeter_avg);
equation
  ks[1] = k_lam;
  ks[2] = k_turb;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Round pipe, or a pipe of slightly irregular section that is treated as round. Give either the diameter or, with <code>use_Dimension = false</code>, the flow area and the wetted perimeter.</p>
<p>The factors on the laminar and the turbulent friction factor of a round pipe are 1 unless <code>k_lam</code> and <code>k_turb</code> are set.</p>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/Resistences_Geometry_PipeLoss_Circle.jpg\"/></p>
</html>"));
end Circle;
