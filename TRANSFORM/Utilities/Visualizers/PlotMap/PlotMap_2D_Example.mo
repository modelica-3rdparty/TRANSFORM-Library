within TRANSFORM.Utilities.Visualizers.PlotMap;
model PlotMap_2D_Example "PlotMap_2D with an image of the library"
  extends TRANSFORM.Utilities.Visualizers.PlotMap.PlotMap_2D(
    imageName="modelica://TRANSFORM/Resources/Images/Icons/Conduction_xy.jpg",
    x_scale={0,1500},
    y_scale={0,6000},
    lowerLeft={10,10},
    upperRight={80,80});

  annotation (defaultComponentName="map",Icon(coordinateSystem(grid={1,1})), Diagram(coordinateSystem(grid=
           {1,1})),
    Documentation(info="<html>
<p><a href=\"modelica://TRANSFORM.Utilities.Visualizers.PlotMap.PlotMap_2D\">PlotMap_2D</a> set up for an image that is part of the library, as a pattern for a map of your own: extend <a href=\"modelica://TRANSFORM.Utilities.Visualizers.PlotMap.PlotMap_2D\">PlotMap_2D</a> the same way with your image, the values of its axes and the corners.</p>
</html>"));
end PlotMap_2D_Example;
