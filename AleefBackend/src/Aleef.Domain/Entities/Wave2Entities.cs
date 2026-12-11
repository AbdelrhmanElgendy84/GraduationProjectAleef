namespace Aleef.Domain.Entities;
public class PrescriptionItem
{
public Guid Id { get; set; } = Guid.NewGuid();
public Guid MedicalRecordId { get; set; }
public MedicalRecord MedicalRecord { get; set; } = null!;
public string MedicineName { get; set; } = string.Empty;
public string Dosage { get; set; } = string.Empty;
public string Frequency { get; set; } = string.Empty;
public int DurationDays { get; set; }
public string? Instructions { get; set; }
}
public class PetDocument
{
public Guid Id { get; set; } = Guid.NewGuid();
public Guid PetId { get; set; }
public Pet Pet { get; set; } = null!;
public string Title { get; set; } = string.Empty;
public string FileUrl { get; set; } = string.Empty;
public string FileType { get; set; } = "image";
public long FileSizeBytes { get; set; }
public DateTime UploadedAt { get; set; } = DateTime.UtcNow;
}
public class VaccineSchedule
{
public Guid Id { get; set; } = Guid.NewGuid();
public string Species { get; set; } = "ﺔﻄﻗ";
public string VaccineName { get; set; } = string.Empty;
public int FirstDoseAgeWeeks { get; set; }
public int RepeatEveryMonths { get; set; }
public bool IsRequired { get; set; } = true;
public string? Notes { get; set; }
}
