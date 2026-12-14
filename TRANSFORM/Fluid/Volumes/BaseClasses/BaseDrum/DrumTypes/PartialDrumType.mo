within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes;
partial model PartialDrumType "Base vessel shape model"
  input SItf.NonDim Vfrac_liquid
    "Fraction of total volume occupied by liquid";
  input SI.Volume V_liquid "Volume of liquid";
  input SI.Volume V_vapor "Volume of vapor";
  SI.Volume V_total "Total pressurizer volume";
  SI.Height level "Liquid level above the vessel bottom";
  Real Region "# of the part that holds the liquid surface, from the bottom";
  SI.Area A_surfaceWTotal "Total inner wall surface area of pressurizer";
  SI.Area A_surfaceWL "Wall-Liquid interfacial area";
  SI.Area A_surfaceWV "Wall-Vapor interfacial area";
  SI.Area A_surfaceVL "Vapor-Liquid interfacial area";
  parameter SI.Volume V_total_parameter = 1 "Total vessel volume, set by each shape";
  annotation (Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
      Documentation(info="<html>
<p>Base of the vessel shapes for <code>Pressurizer</code>, which turn the liquid volume into a level and surface areas. The level counts from the bottom of the vessel.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The wall areas leave out every flat surface: flat ends, and the step between two parts of different radius. No heat passes through them.</li>
</ul>
</html>"));
end PartialDrumType;
