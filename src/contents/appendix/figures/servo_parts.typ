#import "/src/template.typ": template_subfigure
#show: template_subfigure
#show: align.with(horizon)

#grid(
  columns: 6,
  column-gutter: 8pt,
  [
    #figure(caption: [Maze])[
      #image("/src/assets/images/servo_part_maze.png", width: 100%)
    ] <fig:servo_parts.maze>
  ],
  [
    #figure(caption: [Servo mount 1])[
      #image("/src/assets/images/servo_part_mount_1.png", width: 100%)
    ] <fig:servo_parts.mount_1>
  ],
  [
    #figure(caption: [Servo mount 2])[
      #image("/src/assets/images/servo_part_mount_2.png", width: 100%)
    ] <fig:servo_parts.mount_2>
  ],
  [
    #figure(caption: [Servo and pushrod])[
      #image("/src/assets/images/servo_part_pushrod.png", width: 100%)
    ] <fig:servo_parts.pushrod>
  ],
  [
    #figure(caption: [Catcher])[
      #image("/src/assets/images/servo_part_catcher.png", width: 100%)
    ] <fig:servo_parts.catcher>
  ],
  [
    #figure(caption: [Catcher cover])[
      #image("/src/assets/images/servo_part_cover.png", width: 100%)
    ] <fig:servo_parts.cover>
  ],
)
