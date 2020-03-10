# Tips and trikcs

## Upgrade chipyard
git remote add ucb 

## Error fixes
If [error] Caused by: java.lang.NoSuchMethodError: 'void boom.common.BoomCoreParams.<init>(int, int, int, scala.collection.Seq, int, int, int, int, int, int, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boom.ifu.FtqParameters, boom.bpu.BoomBTBParameters, boom.bpu.BimParameters, scala.Option, scala.Option, scala.Option, scala.Option, int, int, int, int, int, int, boolean, scala.math.BigInt, scala.Option, boolean, boolean, boolean, scala.Option, boolean, boolean, scala.Option, int, int, int, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean)'

do 'sbt clean'. A change to the boom core param hasnt been updated because the
makefile system isnt working

