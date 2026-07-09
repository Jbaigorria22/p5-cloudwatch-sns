variable "aws_region" {
  description = "Región de AWS donde se despliega la infraestructura"
  type        = string
  default     = "sa-east-1"
}

variable "alert_email" {
  description = "Email al que se suscribe el SNS Topic para recibir alertas de CloudWatch"
  type        = string
  sensitive   = true
}

variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t2.micro"
}

variable "project_name" {
  description = "Nombre del proyecto, usado como prefijo/tag en los recursos"
  type        = string
  default     = "p5-cloudwatch-sns"
}
