output "application_name" {
  description = "Elastic Beanstalk application name"
  value       = aws_elastic_beanstalk_application.main.name
}

output "environment_name" {
  description = "Elastic Beanstalk environment name"
  value       = aws_elastic_beanstalk_environment.main.name
}

output "environment_id" {
  description = "Elastic Beanstalk environment ID"
  value       = aws_elastic_beanstalk_environment.main.id
}

output "environment_url" {
  description = "Elastic Beanstalk environment URL"
  value       = "http://${aws_elastic_beanstalk_environment.main.cname}"
}

output "cname" {
  description = "Elastic Beanstalk CNAME"
  value       = aws_elastic_beanstalk_environment.main.cname
}

output "endpoint_url" {
  description = "Full endpoint URL"
  value       = aws_elastic_beanstalk_environment.main.endpoint_url
}

output "security_group_id" {
  description = "Security group ID for Elastic Beanstalk"
  value       = local.security_group_id
}

output "iam_instance_profile_name" {
  description = "IAM instance profile name"
  value       = aws_iam_instance_profile.eb_ec2.name
}
