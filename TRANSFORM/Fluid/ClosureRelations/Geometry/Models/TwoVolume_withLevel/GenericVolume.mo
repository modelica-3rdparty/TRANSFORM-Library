within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel;
partial model GenericVolume "Base vessel model with liquid level and vapor volume"
//   Real Region "Liquid-Vapor surface location region identifier";
//   SI.Area crossArea_liquid "Average liquid cross sectional area";
//   SI.Area crossArea_vapor "Average vapor cross sectional area";
  input SI.Volume V_liquid=0 "Liquid volume" annotation (Dialog(tab="Internal Interface",group="Inputs"));
  input SI.Volume V_displaced=0 "Volume of parts inside the vessel, taken as above the liquid" annotation (Dialog(tab="Internal Interface",group="Inputs"));
  SI.Volume V_vapor "Vapor volume";
  SI.Volume V_wall "Wall volume";
  SI.Volume V "Total volume";
  SItf.NonDim Vfrac_liquid = V_liquid/V "Fraction of volume filled with liquid";
  parameter SI.Length level_0(min=0) = 0 "Level at which level_meas is zero" annotation(Dialog(group="Parameters: Zero-level control"));
  parameter SI.Length level_meas_min "Minimum of level_meas, 0 % in level_meas_percentage" annotation(Dialog(group="Parameters: Zero-level control"));
  parameter SI.Length level_meas_max "Maximum of level_meas, 100 % in level_meas_percentage" annotation(Dialog(group="Parameters: Zero-level control"));
  parameter SI.Length level_start=level_0 "Start liquid level" annotation (Dialog(tab="Internal Interface",group="Inputs"));
  parameter SI.Volume V_liquid_start=0 "Liquid volume at level_start" annotation (Dialog(tab="Internal Interface",group="Start values"));
  parameter SI.Volume V_vapor_start=0 "Vapor volume at level_start" annotation (Dialog(tab="Internal Interface",group="Start values"));
  SI.Length level "Liquid level above the vessel bottom";
  SI.Length level_meas = level - level_0 "Measured fluid level (level - level_0)";
  SItf.NonDim level_meas_percentage = 100*(level_meas - level_meas_min)/(level_meas_max - level_meas_min) "Percentage full based on max/min level";
  SI.Area surfaceArea_WL "Wall-Liquid surface area";
  SI.Area surfaceArea_WV "Wall-Vapor surface area";
  SI.Area surfaceArea_VL "Vapor-Liquid interfacial area";
  SI.Area surfaceArea "Internal wall transfer area";
  SI.Area surfaceArea_outer "Outer wall transfer area";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/Geometry_genericVolume.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the vessels that are divided by a liquid level: from the liquid volume of the vessel model, a class that extends this one finds the level, and the surfaces that the liquid and the vapor share with the wall and with each other.</p>
<h4>Equations</h4>
<pre>level_meas = level - level_0
level_meas_percentage = 100*(level_meas - level_meas_min)/(level_meas_max - level_meas_min)</pre>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives the relation between <code>V_liquid</code> and <code>level</code>, the volumes <code>V</code>, <code>V_vapor</code> and <code>V_wall</code>, and all the surface areas. It should also give <code>V_liquid_start</code> and <code>V_vapor_start</code>, the volumes at <code>level_start</code>, as expressions of parameters: <code>Condenser</code> and <code>Deaerator</code> calculate their start mass and energy from them.</li>
<li><code>V_displaced</code> is the space that parts inside the vessel take from the vapor: <code>V_vapor</code> is without it, <code>V</code> with it. Give <code>V_vapor_start</code> without it too.</li>
<li><code>level</code> is counted from the bottom of the vessel, <code>level_meas</code> from <code>level_0</code>.</li>
</ul>
</html>"));
end GenericVolume;
