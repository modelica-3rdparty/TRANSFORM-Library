within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
partial model PartialGeometry "Base pipe cross section model"
  input SI.Length dimension=0.01
    "Characteristic dimension (e.g., hydraulic diameter)" annotation (Dialog(group="Inputs"));
  input SI.Area crossArea=0.25*Modelica.Constants.pi*dimension*dimension
    "Cross-sectional area" annotation (Dialog(group="Inputs"));
  input SI.Length perimeter=Modelica.Constants.pi*dimension "Wetted perimeter" annotation (Dialog(group="Inputs"));
  input SI.Length dlength=1.0 "Pipe length"
    annotation (Dialog(group="Inputs"));
  input SI.Angle angle(min=-Modelica.Constants.pi/2-0.01,max=Modelica.Constants.pi/2+0.01)=0.0 "Vertical angle from the horizontal  (-pi/2 < x <= pi/2)"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Length dheight= dlength*sin(angle)
    "Height change (port_b - port_a)"
    annotation (Dialog(group="Inputs Elevation"));
  input SI.Height roughness=2.5e-5 "Average height of surface asperities"
    annotation (Dialog(group="Inputs"));
  SItf.NonDim ks[2] "Geometric correction coefficients: {laminar, turbulent}";
equation
  assert(abs(perimeter - Modelica.Constants.pi*dimension) <= 0.01*Modelica.Constants.pi*dimension or abs(crossArea - Modelica.Constants.pi*dimension^2/4) > 1e-6*crossArea, "crossArea is the area of a circle, but perimeter is not the circumference of that circle. With dimension and perimeter alone the area is that of a circle: give crossArea too.",
    AssertionLevel.warning);
  annotation (defaultComponentName="geometry",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/Geometry_genericVolume.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the cross sections for <code>PipeLoss</code>: the diameter, flow area, wetted perimeter, length, height change and roughness of one pipe.</p>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>dimension</code>, <code>crossArea</code> and <code>perimeter</code> of its section, and <code>ks</code>, the factors on the friction factor of a round pipe with the same <code>dimension</code>, first for laminar and then for turbulent flow.</li>
<li>A given <code>dheight</code> replaces the height change that follows from <code>dlength</code> and <code>angle</code>.</li>
</ul>
</html>"));
end PartialGeometry;
