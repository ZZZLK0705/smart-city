clear
import delimited "/Users/zzzlk/Desktop/outputsm2.csv"

gen treat_new=(treat==1)


egen city_pre_id=group(city_pre)
reg treat i.m51 i.m34 age i.city_pre_id
