within TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry;
partial model ConductionIcons "Icon of the conduction models, chosen by the shape"
  parameter Integer figure=1 "Index for Icon figure" annotation (choices(
      choice=1 "Plane",
      choice=2 "Cylinder",
      choice=3 "Sphere"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Bitmap(
          extent={{-100,-100},{100,100}},
          fileName="modelica://TRANSFORM/Resources/Images/Icons/Plane_3D.jpg",
          visible=DynamicSelect(true, if figure == 1 then true else false)),
        Bitmap(
          extent={{-100,-100},{100,100}},
          fileName="modelica://TRANSFORM/Resources/Images/Icons/Cylinder_3Dvertical.jpg",
          visible=DynamicSelect(true, if figure == 2 then true else false)),
        Bitmap(
          extent={{-100,-100},{100,100}},
          fileName="modelica://TRANSFORM/Resources/Images/Icons/Sphere_3D.jpg",
          visible=DynamicSelect(true, if figure == 3 then true else false))}),
        Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Icon of the discretized conduction models: a plane, a cylinder or a sphere, after the shape of the chosen geometry. A model that extends it sets <code>figure</code> to the <code>figure</code> of its geometry.</p>
<h4>Use</h4>
<ul>
<li>The picture has no effect on the calculation.</li>
</ul>
</html>"));
end ConductionIcons;
