within TRANSFORM.UsersGuide;
model DiscretizedModels "Discretized Models"
  extends Modelica.Icons.Information;
  annotation (Documentation(info="<html>
<p>Discretized models are organized in a consistent numbering format. When selecting a particular geometry, pay particular attention to the dimensions being specified as this dictates the corresponding dimensions in all underlying variables.</p>
<p>For example.</p>
<ul>
<li>1D - Cylinder_1D_r: r = 1; therefore <code>crossAreas_1[nR + 1]</code> are the areas of the interfaces between volumes along the first dimension, &quot;r&quot;.</li>
<li>2D - Cylinder_2D_theta_z: theta = 1 and z = 2; therefore <code>crossAreas_1[nTheta + 1, nZ]</code> are the areas of the interfaces between volumes along the first dimension, &quot;theta&quot;.</li>
<li>3D - Cylinder_3D: r = 1, theta = 2, and z = 3; Note the 3d components do not contain a specified dimension association. Consistent order is then assumed:</li>
<li><ul>
<li>Planar - x,y,z</li>
<li>Cylinder - r, theta, z</li>
<li>Sphere - r, theta, phi</li>
</ul></li>
</ul>
<h4>Notes</h4>
<ul>
<li>Fluid and HeatAndMassTransfer discretized models are not exactly the same, though the general nodalization approach is similar. This representation is more applicable to the HeatAndMassTransfer models.</li>
<li>The crossAreas* variables represent the area between discretized nodes. It therefore exists only for the discretized dimensions.</li>
<li>The surfaceAreas* variables represent the outer areas of the body in non-discretized dimensions only. This permits interaction with the body in these additional areas which may be important for a particular problem.</li>
<li>In <code>Conduction_1D</code>, <code>Conduction_2D</code>, <code>Conduction_3D</code> and the classes built on them, each volume has one temperature. Temperature differences in a dimension that is not divided into volumes are not resolved.</li>
<li>In these models the geometry sets the number of volumes in each dimension, and the volumes are fixed by it: a density that changes with temperature moves no material between volumes. Each volume has a fixed mass <code>ms</code>: its size at the start of the run times <code>ds_reference</code>, by default the density at the reference temperature of <code>Material</code>, so give the geometry of the cold part. Its stored energy is <code>ms*u</code>. A density that falls with temperature removes no material, and where the geometry changes in time each volume keeps its material: stretching or compressing it does not change its temperature. Material that is really added or lost, as by corrosion or deposition, is not modeled. <code>delta_ms</code> reports the difference to the mass of the current volume at the current density.</li>
<li>In a dimension that does not close on itself, the temperature of an end volume is taken at the port face when that port exposes its state, and at the volume's center otherwise.</li>
<li>The flow models <code>ConductionModel</code> and, for trace substances, <code>DiffusionModel</code> can be replaced. <code>ForwardDifference_1O</code> and <code>ForwardDifferenceMass_1O</code>, the defaults, use one flow and one area for each step between volumes, which is accurate when the wall is thin or has many volumes. <code>ParabolicFlux</code> and <code>ParabolicFluxMass</code> are meant for walls with at least three volumes that are thick, heated or store heat. With them, a volume whose state is not exposed at a face has its average temperature or concentration.</li>
<li>Setting an element of <code>adiabaticDims</code> to true turns off conduction along that dimension; only a port that exposes its state still exchanges heat with the volume next to it. At a side insulated this way, expose the state, or connect the port to something that sets its temperature (<code>Adiabatic</code> does not); otherwise the model does not translate. <code>adiabaticDimsMT</code> does the same for diffusion and the mass ports.</li>
</ul>
<h4>Illustrations to help orient the user</h4>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/discretizedModels_1D.jpg\"/></p>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/discretizedModels_2D.jpg\"/></p>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/discretizedModels_3D.jpg\"/></p>
</html>"));
end DiscretizedModels;
