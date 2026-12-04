import cloudinary from '../config/cloudinary';
import { config } from '../config/index';

export interface CloudinaryUploadResponse {
  secure_url: string;
  public_id: string;
}

function isCloudinaryConfigured(): boolean {
  return Boolean(
    config.cloudinaryName &&
      config.cloudinaryName !== 'mock_cloud' &&
      config.cloudinaryKey &&
      config.cloudinaryKey !== 'mock_api_key' &&
      config.cloudinarySecret &&
      config.cloudinarySecret !== 'mock_api_secret'
  );
}

function detectMimeType(buffer: Buffer): string {
  if (buffer.length >= 4) {
    if (buffer[0] === 0x25 && buffer[1] === 0x50 && buffer[2] === 0x44 && buffer[3] === 0x46) {
      return 'application/pdf';
    }
    if (buffer[0] === 0x89 && buffer[1] === 0x50 && buffer[2] === 0x4e && buffer[3] === 0x47) {
      return 'image/png';
    }
    if (buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) {
      return 'image/jpeg';
    }
  }
  return 'application/octet-stream';
}

/**
 * Upload a file buffer directly to Cloudinary using a stream,
 * or encode to an inline DB-stored data URI when external Cloudinary storage is not configured.
 */
export const uploadImage = (
  fileBuffer: Buffer,
  folder: string,
  options: { filename?: string; resourceType?: 'image' | 'raw' | 'auto' } = {}
): Promise<CloudinaryUploadResponse> => {
  if (!isCloudinaryConfigured()) {
    const mime = detectMimeType(fileBuffer);
    const dataUri = `data:${mime};base64,${fileBuffer.toString('base64')}`;
    const publicId = `db-${folder.replace(/\//g, '-')}-${Date.now()}`;
    return Promise.resolve({
      secure_url: dataUri,
      public_id: publicId,
    });
  }

  return new Promise((resolve, reject) => {
    const uploadStream = cloudinary.uploader.upload_stream(
      {
        folder,
        public_id: options.filename,
        resource_type: options.resourceType || 'auto',
      },
      (error, result) => {
        if (error) {
          return reject(new Error(`Cloudinary upload failed: ${error.message}`));
        }
        if (!result) {
          return reject(new Error('Cloudinary upload returned empty response'));
        }
        resolve({
          secure_url: result.secure_url,
          public_id: result.public_id,
        });
      }
    );
    uploadStream.end(fileBuffer);
  });
};

/**
 * Delete an asset from Cloudinary using its public_id.
 */
export const deleteImage = async (
  publicId: string,
  options: { resourceType?: 'image' | 'raw' | 'auto' } = {}
): Promise<any> => {
  try {
    const resourceType = options.resourceType || 'image';
    const result = await cloudinary.uploader.destroy(publicId, {
      resource_type: resourceType,
    });
    return result;
  } catch (error: any) {
    throw new Error(`Cloudinary deletion failed: ${error.message}`);
  }
};

/**
 * Replace an old asset on Cloudinary with a new one.
 */
export const replaceImage = async (
  oldPublicId: string | null | undefined,
  newFileBuffer: Buffer,
  folder: string,
  options: { filename?: string; resourceType?: 'image' | 'raw' | 'auto' } = {}
): Promise<CloudinaryUploadResponse> => {
  if (oldPublicId) {
    try {
      await deleteImage(oldPublicId, { resourceType: options.resourceType });
    } catch (err: any) {
      console.warn(`⚠️ Failed to delete old asset: ${oldPublicId}. Error: ${err.message}`);
    }
  }
  return uploadImage(newFileBuffer, folder, options);
};
