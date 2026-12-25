within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall;
partial model PartialPipeWithWall "Base pipe wall geometry model"
  parameter Integer nR(min=1) = 1 "# of radial nodes in the wall";
  parameter Integer nZ(min=1) = 1 "# of axial nodes in a wall";
  input SI.Length r_inner "Wall inner radius, from the shape of the pipe unless given"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length ths_wall[nZ] "Wall thickness at each axial node; or give drs"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length drs[nR,nZ](each min=0) "Radial thickness of each wall node"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length dzs[nR,nZ](each min=0) "Axial length of each wall node"
    annotation (Dialog(group="Inputs: Wall"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the pipe shapes with a wall: the inputs that describe a round wall around the pipe, divided into <code>nR</code> nodes along the radius and <code>nZ</code> nodes along the pipe. The shape of the flow path comes from the second class that a shape with a wall extends.</p>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>r_inner</code>, <code>ths_wall</code>, <code>drs</code> and <code>dzs</code>. <code>drs</code> and <code>dzs</code> must agree with <code>ths_wall</code> and the lengths of the pipe volumes: nothing checks this.</li>
<li>The pipe models with a wall join each axial node of the wall to one volume of the pipe, so <code>nZ</code> must be the number of volumes.</li>
</ul>
</html>"));
end PartialPipeWithWall;
