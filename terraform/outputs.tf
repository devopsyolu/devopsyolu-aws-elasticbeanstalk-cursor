output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.db_endpoint
  sensitive   = true
}

output "rds_port" {
  description = "RDS instance port"
  value       = module.rds.db_port
}

output "rds_database_name" {
  description = "RDS database name"
  value       = module.rds.db_name
}

output "elastic_beanstalk_application_name" {
  description = "Elastic Beanstalk application name"
  value       = module.elastic_beanstalk.application_name
}

output "elastic_beanstalk_environment_name" {
  description = "Elastic Beanstalk environment name"
  value       = module.elastic_beanstalk.environment_name
}

output "elastic_beanstalk_environment_url" {
  description = "Elastic Beanstalk environment URL"
  value       = module.elastic_beanstalk.environment_url
}

output "elastic_beanstalk_cname" {
  description = "Elastic Beanstalk CNAME"
  value       = module.elastic_beanstalk.cname
}

output "security_group_id" {
  description = "Security group ID for Elastic Beanstalk"
  value       = module.elastic_beanstalk.security_group_id
}
