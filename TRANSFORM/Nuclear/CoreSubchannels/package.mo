within TRANSFORM.Nuclear;
package CoreSubchannels "Coolant channels with fuel pins and point kinetics"
  extends TRANSFORM.Icons.SystemsPackage;

annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
          {100,100}})),
    Documentation(info="<html>
<p>Coolant channels with the fuel pins they cool, heated by point kinetics. The number in the name counts the solid regions from the center out: 1 is bare fuel, 2 is fuel and cladding, 3 is fuel, gap and cladding. The fuel stays in place; for fuel that flows, build the core from a pipe and <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_atomBased_external\">PointKinetics_L1_atomBased_external</a>.</p>
<h4>Use</h4>
<ul>
<li><code>nPins</code> in the geometry is the number of pins that one channel cools, and <code>nParallel</code> the number of channels; their product is the number of pins in the core.</li>
<li>All powers are those of all channels together, and the heat is generated in region 1 only.</li>
<li>The reactivity feedbacks use the volume average temperature of region 1 and the mass average temperature of the coolant, and are zero at <code>Teffref_fuel</code> and <code>Teffref_coolant</code>. For the signs, the start values and the fission products, see <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased\">PointKinetics_L1_powerBased</a>.</li>
<li>Trace substances of the coolant absorb neutrons with <code>sigmasA_add_start</code>; their <code>C</code> must then be in atoms per kg. The model gives them the neutron flux of the fuel.</li>
</ul>
</html>"));
end CoreSubchannels;
