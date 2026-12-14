within TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes;
partial model PartialDrumType "Base vessel shape model"
  input SItf.NonDim Vfrac_liquid
    "Fraction of total volume occupied by liquid";
  input SI.Volume V_liquid "Volume of liquid";
  input SI.Volume V_vapor "Volume of vapor";
  SI.Volume V_total "Total drum volume";
  SI.Height level "Liquid level above the vessel bottom";
  SI.Height level_vapor "Distance from fluid to top of vessel (i.e., vapor level)";
  Real Region "# of the part that holds the liquid surface, from the bottom";
  SI.Area crossArea_liquid "Average liquid cross sectional area";
  SI.Area crossArea_vapor "Average vapor cross sectional area";
  SI.Area surfaceArea_Wall_total "Total inner wall surface area of drum";
  SI.Area surfaceArea_WL "Wall-Liquid surface area";
  SI.Area surfaceArea_WV "Wall-Vapor area";
  SI.Area surfaceArea_VL "Vapor-Liquid interfacial area";
  annotation (Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
      Documentation(info="<html>
<p>Base of the vessel shapes in this package. <code>BaseClasses.BaseDrum.DrumTypes</code> holds the same shapes for use in <code>Pressurizer</code>, and its <code>PartialDrumType</code> says how the level and the wall areas are counted in both.</p>
</html>"));
end PartialDrumType;
