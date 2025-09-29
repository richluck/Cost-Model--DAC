! TRNSYS Type 65 - CO2吸附系统控制器
! 功能: 控制风机启停、再生过程、系统优化
! 作者: TRNSYS CO2系统
! 版本: 1.0

SUBROUTINE TYPE65(Time,DTIME,PAR,INPUTS,OUTPUTS)
IMPLICIT NONE

! 参数声明
REAL :: Time, DTIME
REAL :: PAR(20), INPUTS(10), OUTPUTS(10)

! 局部变量
REAL :: CO2Conc, Saturation, CurrentTime
REAL :: CO2Threshold, SaturationThreshold, MaxFanSpeed, MinFanSpeed
REAL :: FanControlSignal, RegenControlSignal
REAL :: CO2Error, SaturationError, ControlGain
REAL :: FanSpeed, RegenStatus, SystemStatus

! 静态变量（保持状态）
REAL, SAVE :: LastCO2Conc = 400.0
REAL, SAVE :: LastSaturation = 0.0
REAL, SAVE :: FanOnTime = 0.0
REAL, SAVE :: RegenOnTime = 0.0
REAL, SAVE :: SystemOnTime = 0.0

! 读取参数
CO2Threshold = PAR(1)          ! CO2浓度阈值 (ppm)
SaturationThreshold = PAR(2)   ! 饱和度阈值
MaxFanSpeed = PAR(3)           ! 风机最大速度
MinFanSpeed = PAR(4)           ! 风机最小速度

! 读取输入
CO2Conc = INPUTS(1)            ! 当前CO2浓度 (ppm)
Saturation = INPUTS(2)         ! 当前饱和度
CurrentTime = INPUTS(3)        ! 当前时间

! 控制逻辑
! 1. CO2浓度控制
CO2Error = CO2Conc - CO2Threshold
ControlGain = 0.5

IF (CO2Conc > CO2Threshold + 100) THEN
    ! CO2浓度过高，全速运行
    FanSpeed = MaxFanSpeed
    SystemStatus = 1.0
ELSE IF (CO2Conc > CO2Threshold) THEN
    ! CO2浓度偏高，部分速度运行
    FanSpeed = MinFanSpeed + (MaxFanSpeed - MinFanSpeed) * &
               (CO2Conc - CO2Threshold) / 100.0
    SystemStatus = 1.0
ELSE IF (CO2Conc < CO2Threshold - 50) THEN
    ! CO2浓度正常，停止运行
    FanSpeed = 0.0
    SystemStatus = 0.0
ELSE
    ! CO2浓度接近阈值，维持当前状态
    FanSpeed = LastFanSpeed
    SystemStatus = 0.5
END IF

! 2. 再生控制
IF (Saturation >= SaturationThreshold) THEN
    ! 需要再生
    RegenStatus = 1.0
    RegenOnTime = RegenOnTime + DTIME
ELSE
    ! 不需要再生
    RegenStatus = 0.0
    RegenOnTime = 0.0
END IF

! 3. 系统状态更新
IF (SystemStatus > 0.0) THEN
    FanOnTime = FanOnTime + DTIME
ELSE
    FanOnTime = 0.0
END IF

! 4. 智能控制策略
! 基于历史数据优化控制
IF (FanOnTime > 2.0) THEN
    ! 连续运行超过2小时，检查是否需要调整
    IF (CO2Conc < CO2Threshold - 20) THEN
        FanSpeed = FanSpeed * 0.8  ! 降低速度
    END IF
END IF

! 5. 节能控制
! 夜间或低 occupancy 时降低运行强度
IF (MOD(CurrentTime, 24.0) >= 22.0 .OR. MOD(CurrentTime, 24.0) <= 6.0) THEN
    FanSpeed = FanSpeed * 0.7  ! 夜间降低30%
END IF

! 6. 故障检测
IF (CO2Conc > CO2Threshold + 200) THEN
    ! CO2浓度异常高，可能系统故障
    FanSpeed = MaxFanSpeed
    SystemStatus = 2.0  ! 故障模式
END IF

! 设置输出
OUTPUTS(1) = FanSpeed              ! 风机控制信号 (0-1)
OUTPUTS(2) = RegenStatus           ! 再生控制信号 (0-1)
OUTPUTS(3) = SystemStatus          ! 系统状态 (0=停止, 1=运行, 2=故障)
OUTPUTS(4) = CO2Error              ! CO2浓度误差
OUTPUTS(5) = SaturationError       ! 饱和度误差
OUTPUTS(6) = FanOnTime             ! 风机运行时间 (h)
OUTPUTS(7) = RegenOnTime           ! 再生运行时间 (h)
OUTPUTS(8) = ControlGain           ! 控制增益
OUTPUTS(9) = CO2Threshold          ! CO2阈值
OUTPUTS(10) = SaturationThreshold  ! 饱和度阈值

! 更新静态变量
LastCO2Conc = CO2Conc
LastSaturation = Saturation
LastFanSpeed = FanSpeed

RETURN
END SUBROUTINE TYPE65