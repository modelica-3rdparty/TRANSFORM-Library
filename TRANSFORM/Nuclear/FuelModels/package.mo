within TRANSFORM.Nuclear;
package FuelModels "Conduction models of cylindrical fuel pins"
  extends TRANSFORM.Icons.FuelModelsPackage;

annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
          {100,100}})),
    Documentation(info="<html>
<p>Heat conduction in cylindrical fuel pins of one to three solid regions from the center out, such as fuel, gap and cladding.</p>
<h4>Use</h4>
<ul>
<li><code>Power_in</code> is the power in W of each axial volume, not per length, and for all <code>nParallel</code> pins together; so is the heat flow at <code>heatPorts_b</code>. It is generated in region 1 only, evenly over the radius.</li>
<li>Neighboring regions have the same temperature where they touch: model a gap or contact resistance as a region of its own. So the last row of <code>Ts_start_1</code> and the first row of <code>Ts_start_2</code> are the same nodes and need the same values.</li>
<li><code>zs</code> holds the centers of the axial volumes from the bottom, the first at half its height. The volumes may have unequal heights, which must add up to <code>length</code>.</li>
<li>With <code>r_1_inner</code> above 0 the pin is hollow. No heat leaves through the ends or the inner surface.</li>
</ul>
</html>"));
end FuelModels;
