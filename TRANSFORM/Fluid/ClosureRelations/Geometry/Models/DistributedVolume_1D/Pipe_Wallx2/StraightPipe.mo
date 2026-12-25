within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2;
model StraightPipe "Straight pipe with two walls | Constant cross section"
  import TRANSFORM;
  import TRANSFORM.Math.fillArray_1D;
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe;
  extends PartialPipeWithWall(
    final nZ=nV,
    r_inner = perimeter/(2*Modelica.Constants.pi),
    final ths_wall=fill(sum(dr), nZ),
    final ths_wall_2=fill(sum(dr_2), nZ),
    final drs=transpose(fillArray_1D(dr, nZ)),
    final drs_2=transpose(fillArray_1D(dr_2, nZ)),
    final dzs=fillArray_1D(dlengths, nR),
    final dzs_2=fillArray_1D(dlengths, nR_2));
  input SI.Length th_wall = 0.01 "Inner wall thickness; or give dr"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length th_wall_2 = th_wall "Outer wall thickness; or give dr_2"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length dr[nR](each min=0) = fill(th_wall/nR,nR) "Radial thickness of each radial node of the inner wall"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length dr_2[nR_2](each min=0) = fill(th_wall_2/nR_2,nR_2) "Radial thickness of each radial node of the outer wall"
    annotation (Dialog(group="Inputs: Wall"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Pipe_Wall.StraightPipe</code>, with a second wall around the first, for example insulation. The outer wall has its own thickness <code>th_wall_2</code>, or <code>dr_2</code> for its radial nodes.</p>
<h4>Use</h4>
<ul>
<li>The outer wall has the thickness <code>th_wall</code> unless <code>th_wall_2</code> or <code>dr_2</code> is set, also where the inner wall is given by <code>dr</code>.</li>
</ul>
</html>"));
end StraightPipe;
