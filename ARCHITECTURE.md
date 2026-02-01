# WordPress DevOps Project Architecture

## System Architecture Diagram

```mermaid
graph TB
    subgraph Local["Local Development Environment"]
        DockerCompose["Docker Compose"]
        WP_Local["WordPress Container<br/>Port 8080"]
        MySQL_Local["MySQL Container<br/>Port 3306"]
        phpMyAdmin["phpMyAdmin<br/>Port 8081"]
        
        DockerCompose --> WP_Local
        DockerCompose --> MySQL_Local
        DockerCompose --> phpMyAdmin
        WP_Local --> MySQL_Local
    end
    
    subgraph AWS["AWS Cloud Infrastructure"]
        subgraph VPC["VPC (Default or Custom)"]
            subgraph EB_Env["Elastic Beanstalk Environment"]
                ALB["Application Load Balancer<br/>Port 80/443"]
                
                subgraph ASG["Auto Scaling Group"]
                    EC2_1["EC2 Instance t3.small<br/>WordPress"]
                    EC2_2["EC2 Instance t3.small<br/>WordPress"]
                    EC2_3["EC2 Instance t3.small<br/>WordPress"]
                end
                
                ALB --> EC2_1
                ALB --> EC2_2
                ALB --> EC2_3
            end
            
            subgraph RDS_Subnet["RDS Subnet Group"]
                RDS["RDS MySQL<br/>db.t3.micro<br/>Multi-AZ"]
            end
            
            EB_Env -->|"Port 3306"| RDS
        end
        
        subgraph Security["Security & IAM"]
            EB_SG["EB Security Group<br/>Allow 80/443"]
            RDS_SG["RDS Security Group<br/>Allow 3306 from EB"]
            IAM_EB["IAM Role<br/>EB Service"]
            IAM_EC2["IAM Instance Profile<br/>EC2"]
        end
        
        EB_Env --> EB_SG
        RDS --> RDS_SG
        EB_SG --> RDS_SG
        EB_Env --> IAM_EB
        EC2_1 --> IAM_EC2
        EC2_2 --> IAM_EC2
        EC2_3 --> IAM_EC2
    end
    
    subgraph Terraform["Infrastructure as Code"]
        TF_Main["terraform/main.tf"]
        TF_EB_Module["modules/elastic-beanstalk"]
        TF_RDS_Module["modules/rds"]
        TF_Dev["environments/dev"]
        TF_Prod["environments/prod"]
        
        TF_Main --> TF_EB_Module
        TF_Main --> TF_RDS_Module
        TF_Main --> TF_Dev
        TF_Main --> TF_Prod
    end
    
    subgraph Deployment["Deployment Process"]
        SourceCode["WordPress Source Code"]
        EBExtensions[".ebextensions/<br/>PHP/Apache Config"]
        SourceBundle["Source Bundle<br/>ZIP File"]
        EB_Deploy["EB Deployment"]
        
        SourceCode --> EBExtensions
        SourceCode --> SourceBundle
        EBExtensions --> SourceBundle
        SourceBundle --> EB_Deploy
        EB_Deploy --> EB_Env
    end
    
    subgraph Monitoring["Monitoring & Logging"]
        CloudWatch["CloudWatch Logs"]
        CloudWatchAlarms["CloudWatch Alarms"]
        EB_Health["EB Health Monitoring"]
        
        EC2_1 --> CloudWatch
        EC2_2 --> CloudWatch
        EC2_3 --> CloudWatch
        RDS --> CloudWatch
        CloudWatch --> CloudWatchAlarms
        CloudWatchAlarms --> ASG
        EB_Env --> EB_Health
    end
    
    User["End User"] -->|"HTTP/HTTPS"| ALB
    Developer["Developer"] -->|"Deploy"| Terraform
    Developer -->|"Test Locally"| Local
    Developer -->|"Create Bundle"| Deployment
```

## Deployment Flow Diagram

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Local as Local Environment
    participant TF as Terraform
    participant AWS as AWS Cloud
    participant EB as Elastic Beanstalk
    participant RDS as RDS MySQL
    participant User as End User
    
    Note over Dev,Local: Local Development Phase
    Dev->>Local: Run setup-local.sh
    Local->>Local: Start Docker Compose
    Local->>Local: WordPress + MySQL + phpMyAdmin
    Dev->>Local: Test WordPress locally
    Dev->>Local: Develop and test changes
    
    Note over Dev,TF: Infrastructure Deployment Phase
    Dev->>TF: terraform init
    Dev->>TF: terraform plan -var-file=environments/dev
    TF->>TF: Validate configuration
    Dev->>TF: terraform apply
    TF->>AWS: Create RDS MySQL instance
    AWS->>RDS: Provision db.t3.micro
    TF->>AWS: Create Security Groups
    TF->>AWS: Create IAM Roles
    TF->>AWS: Create Elastic Beanstalk Application
    TF->>AWS: Create EB Environment
    AWS->>EB: Launch EC2 instances
    AWS->>EB: Configure Load Balancer
    AWS->>EB: Setup Auto Scaling
    EB->>RDS: Configure database connection
    
    Note over Dev,EB: Application Deployment Phase
    Dev->>EB: Create source bundle
    Dev->>EB: Upload WordPress ZIP
    EB->>EB: Deploy to EC2 instances
    EB->>EB: Run .ebextensions configs
    EB->>RDS: Test database connection
    EB->>EB: Health check
    
    Note over User,EB: Production Phase
    User->>EB: HTTP Request
    EB->>EB: Load Balancer routes request
    EB->>EB: EC2 instance processes
    EB->>RDS: Query database
    RDS->>EB: Return data
    EB->>User: HTTP Response
    
    Note over EB,AWS: Auto Scaling
    EB->>AWS: Monitor metrics
    AWS->>EB: Scale up/down based on load
```

## Component Relationships

```mermaid
graph LR
    subgraph Code["Source Code"]
        WP_Code["WordPress Files"]
        EB_Config[".ebextensions"]
        WP_Config["wp-config.php"]
    end
    
    subgraph Scripts["Deployment Scripts"]
        Setup_Local["setup-local.sh"]
        Create_Bundle["create-source-bundle.sh"]
        Deploy["deploy.sh"]
    end
    
    subgraph Terraform_Modules["Terraform Modules"]
        EB_Module["elastic-beanstalk"]
        RDS_Module["rds"]
    end
    
    subgraph AWS_Resources["AWS Resources"]
        EB_App["EB Application"]
        EB_Env["EB Environment"]
        RDS_Instance["RDS Instance"]
        Security_Groups["Security Groups"]
        IAM_Roles["IAM Roles"]
    end
    
    WP_Code --> EB_Config
    WP_Config --> EB_Config
    EB_Config --> Create_Bundle
    Create_Bundle --> EB_App
    
    Setup_Local --> WP_Code
    Deploy --> Terraform_Modules
    
    Terraform_Modules --> EB_Module
    Terraform_Modules --> RDS_Module
    EB_Module --> EB_App
    EB_Module --> EB_Env
    RDS_Module --> RDS_Instance
    
    EB_Env --> Security_Groups
    EB_Env --> IAM_Roles
    RDS_Instance --> Security_Groups
    
    EB_App --> EB_Env
```

## Data Flow Diagram

```mermaid
flowchart TD
    Start([User Request]) --> ALB{Application Load<br/>Balancer}
    ALB -->|Route| EC2[EC2 Instance<br/>WordPress]
    
    EC2 -->|Read Config| EnvVars[Environment Variables<br/>DB_HOST, DB_USER, etc.]
    EC2 -->|Connect| RDS[(RDS MySQL<br/>Database)]
    
    RDS -->|Query Result| EC2
    EC2 -->|Process| WP_Logic[WordPress Logic]
    WP_Logic -->|Static Files| EBS[EBS Volume]
    WP_Logic -->|Logs| CloudWatch[CloudWatch Logs]
    
    WP_Logic -->|Response| ALB
    ALB -->|HTTP Response| End([User])
    
    subgraph Monitoring["Monitoring"]
        CloudWatch --> Alarms[CloudWatch Alarms]
        Alarms -->|Trigger| ASG_Auto[Auto Scaling]
        ASG_Auto -->|Scale| EC2
    end
    
    subgraph Storage["Storage"]
        EBS -->|Media Files| S3[S3 Bucket<br/>Optional]
        RDS -->|Backups| RDS_Backup[RDS Automated<br/>Backups]
    end
```

## Security Architecture

```mermaid
graph TB
    subgraph Internet["Internet"]
        User["End User"]
    end
    
    subgraph AWS_Security["AWS Security Layers"]
        ALB_SG["Load Balancer<br/>Security Group<br/>Allow 80/443"]
        EC2_SG["EC2 Security Group<br/>Allow from ALB"]
        RDS_SG["RDS Security Group<br/>Allow 3306 from EC2"]
        
        IAM_Service["IAM Service Role<br/>EB Permissions"]
        IAM_Instance["IAM Instance Profile<br/>EC2 Permissions"]
    end
    
    subgraph Encryption["Encryption"]
        TLS["TLS/SSL<br/>In Transit"]
        RDS_Encrypt["RDS Encryption<br/>At Rest"]
        EBS_Encrypt["EBS Encryption<br/>At Rest"]
    end
    
    subgraph Secrets["Secrets Management"]
        EnvVars["Environment Variables<br/>Non-sensitive"]
        ParamStore["Parameter Store<br/>Sensitive Data"]
        SecretsMgr["Secrets Manager<br/>Database Credentials"]
    end
    
    User -->|HTTPS| ALB_SG
    ALB_SG -->|Internal| EC2_SG
    EC2_SG -->|Port 3306| RDS_SG
    
    ALB_SG --> TLS
    RDS_SG --> RDS_Encrypt
    EC2_SG --> EBS_Encrypt
    
    EC2_SG --> IAM_Instance
    ALB_SG --> IAM_Service
    
    EC2_SG --> EnvVars
    EC2_SG --> ParamStore
    RDS_SG --> SecretsMgr
```

## Cost Optimization Flow

```mermaid
graph TD
    Start([Deployment]) --> Env{Environment?}
    
    Env -->|Dev| Dev_Config["db.t3.micro<br/>t3.small<br/>Single AZ<br/>~$53/month"]
    Env -->|Prod| Prod_Config["db.t3.small<br/>t3.medium x2<br/>Multi-AZ<br/>~$152/month"]
    
    Dev_Config --> AutoScale["Auto Scaling<br/>Min: 1, Max: 2"]
    Prod_Config --> AutoScale_Prod["Auto Scaling<br/>Min: 2, Max: 4"]
    
    AutoScale --> Monitor[CloudWatch<br/>Monitoring]
    AutoScale_Prod --> Monitor
    
    Monitor -->|Low Traffic| ScaleDown[Scale Down<br/>Reduce Costs]
    Monitor -->|High Traffic| ScaleUp[Scale Up<br/>Handle Load]
    
    ScaleDown --> Backup[Automated Backups<br/>7 days retention]
    ScaleUp --> Backup
    
    Backup --> S3_Lifecycle[S3 Lifecycle<br/>Archive Old Logs]
    S3_Lifecycle --> CostAlert[Cost Alerts<br/>CloudWatch Billing]
    
    CostAlert --> End([Optimized Costs])
```
